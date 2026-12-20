# Call-selection simulation: rules at 62c722a

Source: 62c722a (HEAD 62c722a). Level 11. Version 6 window on: true. 1000 calls a profile; 2000 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 112. CallService.offersFor gives 40 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **19**: 11 Maplewood, 8 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 8 in 19 = 42%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 63 |
| can ring | 40 |
| job above the player's level | 9 |

Maplewood jobs that can ring: CenterGardening, FencePainting, GroundsGardening, GroundsMowing, HardwareRoute, HomeCleaning, HouseCleaning, LeafBlowing, MixedRoute, PressureWashing, WindowCleaning.

**Westbridge, job by job:**

| Customer | Job | Level | Can ring? |
|---|---|---|---|
| Becker (Harvest Foods) | DryGoodsRun | 12 | job above the player's level |
| Becker (Harvest Foods) | KitchenSupply | 12 | job above the player's level |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Chen (Star Laundry) | GarmentCollection | 12 | job above the player's level |
| Dawson (Westbridge Travel Center) | ForecourtWash | 11 | yes |
| Delgado (Precision Auto Spa) | ExteriorDetail | 11 | yes |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | job above the player's level |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | job above the player's level |
| Sawyer (Sawyer Lumber) | HartwellRestock | 12 | job above the player's level |
| Sawyer (Sawyer Lumber) | YardCleanup | 11 | yes |
| Vasquez (Brightwater Linen) | LinenDelivery | 12 | job above the player's level |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 17 | 2 |
| Bike, nothing fitted | 0 | 17 | 2 |
| Bike and basket | 2 | 18 | 1 |
| Bike, basket and panniers | 4 | 19 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 44% (441 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 19% | 2 | 1 | 8 | 17 |
| P2 | Settled: no bike (no cargo), accepts every call | 48% (483 of 1000) | 17 (9 + 8) | 23 (7) | 1% | 21% | 2 | 1 | 8 | 17 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 46% (463 of 1000) | 17 (9 + 8) | 22 (7) | 1% | 21% | 2 | 1 | 10 | 17 |
| P4 | Settled: bike with the basket only | 47% (466 of 1000) | 18 (10 + 8) | 23 (7) | 0% | 22% | 2 | 1 | 9 | 17 |
| P5 | Settled: standing in Westbridge at the start | 44% (436 of 1000) | 19 (11 + 8) | 23 (7) | 0% | 17% | 3 | 1 | 11 | 17 |
| P6 | Settled: declines every Maplewood call | 43% (427 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 20% | 2 | 1 | 8 | 34 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 41% (411 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 20% | 2 | 1 | 14 | 22 |
| P8 | Settled: on the Cleaning course | 44% (438 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 19% | 2 | 1 | 9 | 17 |
| P9 | Settled: Preferred Work Landscaping | 40% (398 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 24% | 2 | 1 | 12 | 16 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 42% (425 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 21% | 3 | 1 | 11 | 17 |
| P11 | Just reached Level 11, declines every Maplewood call | 41% (413 of 1000) | 19 (11 + 8) | 23 (7) | 0% | 18% | 2 | 1 | 14 | 35 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 44% (440 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 20% | 2 | 1 | 10 | 30 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 67% (667 of 1000) | 23 (6 + 17) | 25 (11) | 0% | 15% | 2 | 1 | 5 | 15 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Collins 18% | Bennett 10% | 28% | 5 | 1 |
| P2 | Collins 18% | Bennett 12% | 29% | 4 | 1 |
| P3 | Collins 20% | Bennett 12% | 31% | 4 | 1 |
| P4 | Collins 17% | Bennett 14% | 31% | 5 | 1 |
| P5 | Collins 19% | Foster 10% | 29% | 5 | 1 |
| P6 | Collins 18% | Bennett 11% | 29% | 4 | 1 |
| P7 | Collins 19% | Bennett 12% | 31% | 5 | 1 |
| P8 | Collins 18% | Foster 11% | 29% | 5 | 1 |
| P9 | Collins 21% | Foster 18% | 39% | 5 | 1 |
| P10 | Collins 18% | Foster 10% | 28% | 5 | 1 |
| P11 | Collins 18% | Foster 11% | 30% | 5 | 1 |
| P12 | Collins 18% | Bennett 10% | 28% | 5 | 1 |
| P13 | Becker 10% | Collins 8% | 19% | 4 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | ExteriorDetail | ForecourtWash | FrontageLeaves | StorefrontWindows | TownHallDocuments | TownHallLawn | WarehouseSweep | YardCleanup |
|---|---|---|---|---|---|---|---|---|
| P1 | 62 | 57 | 58 | 53 | 43 | 57 | 55 | 56 |
| P2 | 60 | 65 | 49 | 68 | 62 | 56 | 61 | 62 |
| P3 | 55 | 58 | 51 | 61 | 52 | 63 | 56 | 67 |
| P4 | 56 | 47 | 56 | 62 | 54 | 84 | 50 | 57 |
| P5 | 60 | 55 | 48 | 48 | 49 | 51 | 59 | 66 |
| P6 | 49 | 53 | 50 | 47 | 51 | 57 | 65 | 55 |
| P7 | 55 | 44 | 48 | 39 | 66 | 50 | 55 | 54 |
| P8 | 44 | 59 | 47 | 63 | 55 | 47 | 63 | 60 |
| P9 | 42 | 43 | 75 | 40 | 30 | 85 | 43 | 40 |
| P10 | 57 | 68 | 57 | 60 | 37 | 48 | 48 | 50 |
| P11 | 64 | 48 | 43 | 44 | 59 | 47 | 49 | 59 |
| P12 | 62 | 55 | 46 | 53 | 54 | 45 | 57 | 68 |
| P13 | 37 | 65 | 54 | 49 | 33 | 50 | 44 | 46 |

**P1, calls by job:** WindowCleaning 67, LeafBlowing 65, ExteriorDetail 62, HouseCleaning 60, FencePainting 58, FrontageLeaves 58, ForecourtWash 57, TownHallLawn 57, YardCleanup 56, WarehouseSweep 55, HomeCleaning 54, StorefrontWindows 53, PressureWashing 52, GroundsMowing 50, GroundsGardening 46, TownHallDocuments 43, CenterGardening 41, MixedRoute 34, HardwareRoute 32.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 44% | 3551 |
| P2 | 1000 | 48% | 3601 |
| P3 | 1000 | 46% | 3582 |
| P4 | 1000 | 47% | 3612 |
| P5 | 1000 | 44% | 3527 |
| P6 | 427 | 100% | 1787 |
| P7 | 722 | 43% | 2696 |
| P8 | 1000 | 44% | 3552 |
| P9 | 1000 | 40% | 3670 |
| P10 | 1000 | 42% | 3528 |
| P11 | 413 | 100% | 1722 |
| P12 | 492 | 89% | 2010 |
| P13 | 1000 | 67% | 3951 |

**P10, Westbridge introductions:** Ortiz at 3 min, Sawyer at 6 min, Bennett at 9 min, Hayes at 12 min, Delgado at 15 min, Becker at 23 min, Dawson at 32 min.

**P11, Westbridge introductions:** Ortiz at 4 min, Sawyer at 7 min, Bennett at 10 min, Hayes at 13 min, Becker at 16 min, Delgado at 19 min, Dawson at 33 min.

**P12, Westbridge introductions:** Ortiz at 3 min, Sawyer at 6 min, Bennett at 9 min, Hayes at 12 min, Becker at 15 min, Delgado at 18 min, Dawson at 32 min.

## 3. 2000 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 20.3 (16–24) | 7.5 | 12.7 | 99.9% | 171 |
| S2. Accepts every call, on the Cleaning course | 20.4 (16–24) | 7.5 | 12.9 | 99.9% | 169 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 19.8 (16–24) | 7.5 | 12.3 | 99.7% | 128 |
| S4. Settled save (everyone met), accepts every call | 22.2 (18–26) | 7.7 | 14.5 | 100.0% | 175 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 16.6 (12–21) | 7.2 | 9.4 | 97.2% | 83 |
| S6. Julie's way, every Maplewood call declined | 14.8 (10–19) | 6.8 | 7.9 | 93.8% | 67 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 12.4 (8–16) | 4.6 | 7.7 | 96.2% | 70 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.2% | 46 | 5.9% | 44 | 0.0% | 0.0% | 69.2% |
| S2. Accepts every call, on the Cleaning course | 0.3% | 46 | 7.6% | 44 | 0.0% | 0.0% | 72.9% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.2% | 45 | 6.2% | 42 | 0.0% | 0.0% | 67.2% |
| S4. Settled save (everyone met), accepts every call | 0.1% | 50 | 4.3% | 50 | 0.0% | 0.0% | 76.8% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.7% | 37 | 12.2% | 33 | 0.1% | 0.0% | 50.2% |
| S6. Julie's way, every Maplewood call declined | 1.1% | 33 | 18.8% | 27 | 0.1% | 0.1% | 37.9% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 100.0% | 37 | 100.0% | 31 | 100.0% | 39.0% | 68.3% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge jobs the session lets ring)

| Session | Every built Westbridge job rang | The busiest Westbridge job at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 60.6% | 71.4% | 19.2% | 29.4% | 3.6 | 13 | 31 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 61.1% | 70.5% | 18.6% | 27.7% | 3.5 | 13 | 30 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 58.0% | 73.5% | 19.3% | 29.8% | 3.6 | 12 | 31 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 68.8% | 75.6% | 18.3% | 27.6% | 3.6 | 3 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 40.7% | 59.5% | 20.9% | 32.7% | 3.8 | 8 | 29 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 28.8% | 52.1% | 21.9% | 34.6% | 4.0 | 6 | 28 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 68.3% | 77.5% | 23.1% | 36.7% | 4.0 | 8 | 27 (100.0%) |

## 4. The first Level 11 call: Mrs. Bennett's documents run (500 runs of 30 calls each)

Julie approved (L2): the first Level 11 call is Mrs. Bennett's documents run (TownHallDocuments), for every Level 11 player who hasn't done it, her own save included. Her introduction comes first. If the run is declined or missed, it comes back once after two other calls; after a second decline it joins the rotation at twice the chance. A save that has done it is left alone.

| # | Run | Mrs. Bennett known by the end | She called (in the run's calls) | Her introduction before her first call | The first call after her introduction is the documents run | Seconds from her introduction to it (mean, max) | The run's very first call is the documents run | Introduced at (minutes, mean) |
|---|---|---|---|---|---|---|---|---|
| FC-A | Just reached Level 11, accepts every call | 100.0% | 97.8% | 100.0% | 5.6% | 108 (at most 302) | 0.0% | 9.5 |
| FC-B | Just reached Level 11, declines the documents run the first time | 100.0% | 97.2% | 100.0% | 8.6% | 113 (at most 284) | 0.0% | 9.5 |
| FC-C | Just reached Level 11, misses the documents run the first time | 100.0% | 96.8% | 100.0% | 9.0% | 114 (at most 311) | 0.0% | 9.5 |
| FC-D | Just reached Level 11, declines the documents run twice | 100.0% | 97.2% | 100.0% | 7.0% | 85 (at most 252) | 0.0% | 9.5 |
| FC-E | A save like Julie's (everyone met but Mrs. Bennett, never introduced), from the moment she joins, accepts every call | 100.0% | 96.6% | 100.0% | 7.4% | 122 (at most 330) | 0.0% | 2.5 |
| FC-F | A save like Julie's, from the moment she joins, answered her way | 100.0% | 98.2% | 100.0% | 6.4% | 136 (at most 266) | 0.0% | 2.5 |
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 97.2% | 100.0% | – | – | 5.6% | – |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | 100.0% | 97.8% | 100.0% | 7.8% | 128 (at most 278) | 0.0% | 2.5 |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | 100.0% | 97.8% | 100.0% | 5.2% | 118 (at most 283) | 0.0% | 2.5 |

**Declined or missed:** when the documents run comes back.

| # | Run | Runs where it was declined or missed the first time | It rang again as the third call after (two other calls between) | It rang again within 3 calls | Declined twice | After the second decline, it rang again as the third call after |
|---|---|---|---|---|---|---|
| FC-B | Just reached Level 11, declines the documents run the first time | 402 | 6.5% | 9.5% | 0 | – |
| FC-C | Just reached Level 11, misses the documents run the first time | 389 | 4.9% | 7.7% | 0 | – |
| FC-D | Just reached Level 11, declines the documents run twice | 387 | 4.7% | 6.7% | 210 | 4.3% |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | 411 | 4.4% | 7.5% | 0 | – |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | 411 | 4.9% | 7.5% | 0 | – |

**Her introduction and the start of the session:** how long after the welcome her introduction comes, and whether calls wait for it. On a save like Julie's the run starts the moment she joins, so the 2-minute quiet start applies.

| # | Run | The welcome to her introduction (seconds, mean and most) | No call rang before her introduction, unless 60 seconds had passed |
|---|---|---|---|
| FC-A | Just reached Level 11, accepts every call | 540 (at most 540) | 0.0% |
| FC-B | Just reached Level 11, declines the documents run the first time | 540 (at most 540) | 0.0% |
| FC-C | Just reached Level 11, misses the documents run the first time | 540 (at most 540) | 0.0% |
| FC-D | Just reached Level 11, declines the documents run twice | 540 (at most 540) | 0.0% |
| FC-E | A save like Julie's (everyone met but Mrs. Bennett, never introduced), from the moment she joins, accepts every call | – | 0.0% |
| FC-F | A save like Julie's, from the moment she joins, answered her way | – | 0.0% |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | – | 0.0% |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | – | 0.0% |

## 5. The requirements, checked

Julie's approved figures (L1, L2): Westbridge 70% of calls at Levels 11–12; no customer above twice their district's average; the documents run first. The balance (R11) is read in the pick itself: every 20th pick of every profile is swept exactly, so no sampling. A share over a session is measured, so where it's compared with the balance (R11p, and R11 on a commit without Calls.pickCall) 10% is allowed for sampling (up to 2.2× the district's average).

**8 of 18 pass.** R11p awaits Julie's decision.

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job rings (at least 20 times in each Level 11 1,000-call profile) | ✅ pass | fewest: 30 (TownHallDocuments in P9) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ❌ fail | 41% (P7) to 67% (P13) |
| R3 | In 9 of 10 fifty-call sessions (S1, S4, S5): every built Westbridge job rings, and the busiest gets at most twice the average | ❌ fail | S1: 61% and 71%; S4: 69% and 76%; S5: 41% and 60% |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 1.3%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 33% (P13); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ❌ fail | P2 48%, P3 46%; Cleaning 48% of P8's calls (45% in P1); Landscaping 51% of P9's (32% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | -0.7 and -1.4 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ❌ fail | met by 31 min (100% of sessions); first call at 13 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average (no Calls.pickCall in this commit: over 1000-call sessions without a course or Preferred Work, at most 2.2×) | ❌ fail | highest 5.45× (Collins in P3, Maplewood) |
| R11p | With a course or Preferred Work (P8, P9), no customer above twice their district's average over a session (at most 2.2×), if Julie decides the balance holds there | ⏳ Julie's decision | highest 5.63× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer calls, in 9 of 10 fifty-call sessions (S1, S5) | ❌ fail | S1 69%, S5 50% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ❌ fail | S1 45%, S5 29% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ❌ fail | FC-A 6%, FC-E 7%, FC-F 6% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ❌ fail | FC-B 6%; FC-C 5%; FC-H 4%; FC-I 5%; after a second decline, as the third call again in 4% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ❌ fail | FC-E 0%, FC-F 0% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 6% of runs |

## 6. A save like Julie's, every call declined (20000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 44% | 23.8% | 12.2–13.1% | 5.14× (Collins) | 1 |
| Gameplay's Studio save (the six others met, one job each) | 45% | 24.3% | 12.1–13.3% | 5.09× (Collins) | 0 |

## 7. The customer balance in one pick (exact, no sampling)

This commit has no `Calls.pickCall` (the pick before Julie's L1): nothing to sweep.

