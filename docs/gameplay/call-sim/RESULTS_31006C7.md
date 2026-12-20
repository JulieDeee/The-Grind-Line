# Call-selection simulation: rules at 31006c7

Source: 31006c7 (HEAD 31006c7). Level 11. Version 6 window on: true. 1000 calls a profile; 2000 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 120. CallService.offersFor gives 40 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **19**: 11 Maplewood, 8 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 8 in 19 = 42%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 63 |
| can ring | 40 |
| job above the player's level | 9 |
| pending: its pay and XP wait for Julie | 8 |

Maplewood jobs that can ring: CenterGardening, FencePainting, GroundsGardening, GroundsMowing, HardwareRoute, HomeCleaning, HouseCleaning, LeafBlowing, MixedRoute, PressureWashing, WindowCleaning.

**Westbridge, job by job:**

| Customer | Job | Level | Can ring? |
|---|---|---|---|
| Becker (Harvest Foods) | DryGoodsRun | 12 | job above the player's level |
| Becker (Harvest Foods) | HarvestAisleSweep | 11 | pending: its pay and XP wait for Julie |
| Becker (Harvest Foods) | HarvestStripLeaves | 11 | pending: its pay and XP wait for Julie |
| Becker (Harvest Foods) | KitchenSupply | 12 | job above the player's level |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | pending: its pay and XP wait for Julie |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | pending: its pay and XP wait for Julie |
| Chen (Star Laundry) | GarmentCollection | 12 | job above the player's level |
| Dawson (Westbridge Travel Center) | ForecourtWash | 11 | yes |
| Delgado (Precision Auto Spa) | ExteriorDetail | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionForecourtLeaves | 11 | pending: its pay and XP wait for Julie |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | 11 | pending: its pay and XP wait for Julie |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | pending: its pay and XP wait for Julie |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | job above the player's level |
| Sawyer (Sawyer Lumber) | HartwellRestock | 12 | job above the player's level |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | 11 | pending: its pay and XP wait for Julie |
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
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 71% (710 of 1000) | 19 (11 + 8) | 23 (7) | 0% | 11% | 2 | 1 | 5 | 17 |
| P2 | Settled: no bike (no cargo), accepts every call | 71% (713 of 1000) | 17 (9 + 8) | 23 (7) | 1% | 14% | 2 | 1 | 7 | 17 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 71% (708 of 1000) | 17 (9 + 8) | 23 (7) | 1% | 12% | 2 | 1 | 4 | 17 |
| P4 | Settled: bike with the basket only | 72% (721 of 1000) | 18 (10 + 8) | 23 (7) | 0% | 13% | 2 | 1 | 5 | 17 |
| P5 | Settled: standing in Westbridge at the start | 69% (686 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 10% | 3 | 1 | 7 | 16 |
| P6 | Settled: declines every Maplewood call | 70% (695 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 11% | 3 | 1 | 5 | 23 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 69% (690 of 1000) | 19 (11 + 8) | 23 (7) | 0% | 12% | 2 | 1 | 5 | 22 |
| P8 | Settled: on the Cleaning course | 63% (630 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 14% | 2 | 1 | 6 | 16 |
| P9 | Settled: Preferred Work Landscaping | 51% (509 of 1000) | 19 (11 + 8) | 23 (7) | 1% | 14% | 2 | 1 | 8 | 16 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 69% (691 of 1000) | 19 (11 + 8) | 23 (7) | 0% | 11% | 2 | 1 | 7 | 17 |
| P11 | Just reached Level 11, declines every Maplewood call | 70% (704 of 1000) | 19 (11 + 8) | 23 (7) | 0% | 12% | 2 | 1 | 6 | 23 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 73% (728 of 1000) | 19 (11 + 8) | 23 (7) | 0% | 14% | 2 | 1 | 5 | 21 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 70% (699 of 1000) | 23 (6 + 17) | 25 (11) | 0% | 8% | 2 | 1 | 5 | 15 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Bennett 15% | Sawyer 10% | 26% | 4 | 1 |
| P2 | Bennett 15% | Sawyer 10% | 25% | 3 | 1 |
| P3 | Bennett 15% | Ortiz 10% | 25% | 4 | 1 |
| P4 | Bennett 15% | Hayes 10% | 25% | 4 | 1 |
| P5 | Bennett 14% | Sawyer 10% | 24% | 4 | 1 |
| P6 | Bennett 15% | Dawson 10% | 25% | 4 | 1 |
| P7 | Bennett 14% | Ortiz 10% | 24% | 4 | 1 |
| P8 | Bennett 14% | Delgado 9% | 23% | 4 | 1 |
| P9 | Collins 21% | Foster 16% | 36% | 4 | 1 |
| P10 | Bennett 14% | Sawyer 10% | 24% | 3 | 1 |
| P11 | Bennett 14% | Becker 10% | 24% | 3 | 1 |
| P12 | Bennett 15% | Becker 11% | 26% | 4 | 1 |
| P13 | Becker 9% | Sawyer 9% | 18% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | ExteriorDetail | ForecourtWash | FrontageLeaves | StorefrontWindows | TownHallDocuments | TownHallLawn | WarehouseSweep | YardCleanup |
|---|---|---|---|---|---|---|---|---|
| P1 | 95 | 92 | 92 | 87 | 79 | 75 | 88 | 102 |
| P2 | 98 | 92 | 95 | 92 | 76 | 72 | 88 | 100 |
| P3 | 97 | 86 | 99 | 86 | 79 | 73 | 96 | 92 |
| P4 | 95 | 95 | 90 | 93 | 76 | 74 | 102 | 96 |
| P5 | 93 | 91 | 92 | 86 | 65 | 78 | 84 | 97 |
| P6 | 90 | 99 | 83 | 92 | 77 | 73 | 92 | 89 |
| P7 | 91 | 85 | 95 | 88 | 68 | 77 | 94 | 92 |
| P8 | 86 | 80 | 83 | 85 | 61 | 83 | 76 | 76 |
| P9 | 57 | 63 | 72 | 64 | 47 | 81 | 58 | 67 |
| P10 | 90 | 86 | 89 | 94 | 69 | 70 | 96 | 97 |
| P11 | 94 | 98 | 89 | 98 | 69 | 69 | 97 | 90 |
| P12 | 87 | 100 | 95 | 106 | 73 | 78 | 93 | 96 |
| P13 | 63 | 56 | 64 | 52 | 18 | 60 | 61 | 65 |

**P1, calls by job:** YardCleanup 102, ExteriorDetail 95, ForecourtWash 92, FrontageLeaves 92, WarehouseSweep 88, StorefrontWindows 87, TownHallDocuments 79, TownHallLawn 75, FencePainting 59, HouseCleaning 53, PressureWashing 45, HomeCleaning 32, HardwareRoute 24, GroundsGardening 18, MixedRoute 15, GroundsMowing 13, CenterGardening 11, LeafBlowing 11, WindowCleaning 9.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 71% | 3618 |
| P2 | 1000 | 71% | 3576 |
| P3 | 1000 | 71% | 3611 |
| P4 | 1000 | 72% | 3607 |
| P5 | 1000 | 69% | 3642 |
| P6 | 695 | 100% | 2647 |
| P7 | 722 | 69% | 2749 |
| P8 | 1000 | 63% | 3671 |
| P9 | 1000 | 51% | 3752 |
| P10 | 1000 | 69% | 3584 |
| P11 | 704 | 100% | 2661 |
| P12 | 757 | 96% | 2859 |
| P13 | 1000 | 70% | 3883 |

**P10, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Delgado at 13 min, Becker at 17 min, Dawson at 30 min.

**P11, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Delgado at 16 min, Dawson at 25 min.

**P12, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Delgado at 16 min, Dawson at 28 min.

## 3. 2000 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 34.7 (31–39) | 8.0 | 26.7 | 100.0% | 179 |
| S2. Accepts every call, on the Cleaning course | 30.3 (26–34) | 8.0 | 22.3 | 100.0% | 179 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 34.4 (30–38) | 8.0 | 26.4 | 100.0% | 134 |
| S4. Settled save (everyone met), accepts every call | 35.0 (31–39) | 8.0 | 27.0 | 100.0% | 179 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 34.5 (30–39) | 8.0 | 26.5 | 100.0% | 135 |
| S6. Julie's way, every Maplewood call declined | 34.4 (30–39) | 8.0 | 26.4 | 100.0% | 129 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 27.1 (22–32) | 5.0 | 22.1 | 100.0% | 110 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 50 | 0.0% | 46 | 0.0% | 0.0% | 100.0% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 50 | 0.1% | 46 | 0.0% | 0.0% | 99.5% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 50 | 0.0% | 44 | 0.0% | 0.0% | 100.0% |
| S4. Settled save (everyone met), accepts every call | 0.0% | 50 | 0.0% | 50 | 0.0% | 0.0% | 100.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 50 | 0.0% | 44 | 0.0% | 0.0% | 100.0% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 50 | 0.0% | 43 | 0.0% | 0.0% | 100.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 100.0% | 50 | 100.0% | 36 | 100.0% | 0.0% | 100.0% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge jobs the session lets ring)

| Session | Every built Westbridge job rang | The busiest Westbridge job at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 99.9% | 100.0% | 15.9% | 7.5% | 2.9 | 1 | 26 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 99.5% | 99.1% | 14.9% | 12.4% | 2.9 | 1 | 28 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 100.0% | 100.0% | 16.4% | 7.5% | 3.0 | 1 | 26 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 99.7% | 100.0% | 15.1% | 7.4% | 2.9 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 100.0% | 100.0% | 16.2% | 7.4% | 2.9 | 1 | 24 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 100.0% | 100.0% | 16.2% | 7.6% | 2.9 | 1 | 23 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 100.0% | 100.0% | 13.6% | 11.0% | 3.1 | 7 | 22 (100.0%) |

## 4. The first Level 11 call: Mrs. Bennett's documents run (500 runs of 30 calls each)

Julie approved (L2): the first Level 11 call is Mrs. Bennett's documents run (TownHallDocuments), for every Level 11 player who hasn't done it, her own save included. Her introduction comes first. If the run is declined or missed, it comes back once after two other calls; after a second decline it joins the rotation at twice the chance. A save that has done it is left alone.

| # | Run | Mrs. Bennett known by the end | She called (in the run's calls) | Her introduction before her first call | The first call after her introduction is the documents run | Seconds from her introduction to it (mean, max) | The run's very first call is the documents run | Introduced at (minutes, mean) |
|---|---|---|---|---|---|---|---|---|
| FC-A | Just reached Level 11, accepts every call | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.7 |
| FC-B | Just reached Level 11, declines the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.7 |
| FC-C | Just reached Level 11, misses the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.7 |
| FC-D | Just reached Level 11, declines the documents run twice | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.7 |
| FC-E | A save like Julie's (everyone met but Mrs. Bennett, never introduced), from the moment she joins, accepts every call | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |
| FC-F | A save like Julie's, from the moment she joins, answered her way | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 100.0% | 100.0% | – | – | 8.4% | – |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |

**Declined or missed:** when the documents run comes back.

| # | Run | Runs where it was declined or missed the first time | It rang again as the third call after (two other calls between) | It rang again within 3 calls | Declined twice | After the second decline, it rang again as the third call after |
|---|---|---|---|---|---|---|
| FC-B | Just reached Level 11, declines the documents run the first time | 500 | 100.0% | 100.0% | 0 | – |
| FC-C | Just reached Level 11, misses the documents run the first time | 500 | 100.0% | 100.0% | 0 | – |
| FC-D | Just reached Level 11, declines the documents run twice | 500 | 100.0% | 100.0% | 500 | 1.6% |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | 500 | 100.0% | 100.0% | 0 | – |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | 500 | 100.0% | 100.0% | 0 | – |

**Her introduction and the start of the session:** how long after the welcome her introduction comes, and whether calls wait for it. On a save like Julie's the run starts the moment she joins, so the 2-minute quiet start applies.

| # | Run | The welcome to her introduction (seconds, mean and most) | No call rang before her introduction, unless 60 seconds had passed |
|---|---|---|---|
| FC-A | Just reached Level 11, accepts every call | 30 (at most 30) | 100.0% |
| FC-B | Just reached Level 11, declines the documents run the first time | 30 (at most 30) | 100.0% |
| FC-C | Just reached Level 11, misses the documents run the first time | 30 (at most 30) | 100.0% |
| FC-D | Just reached Level 11, declines the documents run twice | 30 (at most 30) | 100.0% |
| FC-E | A save like Julie's (everyone met but Mrs. Bennett, never introduced), from the moment she joins, accepts every call | – | 100.0% |
| FC-F | A save like Julie's, from the moment she joins, answered her way | – | 100.0% |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | – | 100.0% |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | – | 100.0% |

## 5. The requirements, checked

Julie's approved figures (L1, L2): Westbridge 70% of calls at Levels 11–12; no customer above twice their district's average; the documents run first. The balance (R11) is read in the pick itself: every 20th pick of every profile without a course or Preferred Work is swept exactly, so no sampling (with either on, Julie decided the customers who do that work may call more, 2026-12-20; R6 judges those profiles). On a commit without Calls.pickCall, R11 compares the share over each session, allowing 10% for sampling (up to 2.2× the district's average).

**19 of 19 pass.**

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job rings (at least 20 times in each Level 11 1,000-call profile) | ✅ pass | fewest: 47 (TownHallDocuments in P9) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 69% (P5) to 73% (P12) |
| R3 | In 9 of 10 fifty-call sessions (S1, S4, S5): every built Westbridge job rings, and the busiest gets at most twice the average | ✅ pass | S1: 100% and 100%; S4: 100% and 100%; S5: 100% and 100% |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 1.3%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 27% (P12); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 71%, P3 71%; Cleaning 48% of P8's calls (51% in P1); Landscaping 50% of P9's (22% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | +0.4 and +0.9 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 26 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Delgado in P13, Westbridge), in 549 picks; over 1000-call sessions 2.47× (Foster in P12, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 6.75× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer calls, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 95%, S5 94% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ✅ pass | FC-A 100%, FC-E 100%, FC-F 100% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ✅ pass | FC-B 100%; FC-C 100%; FC-H 100%; FC-I 100%; after a second decline, as the third call again in 2% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ✅ pass | FC-E 100%, FC-F 100% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 8% of runs |
| W1 | Nothing pending is ever offered or rung (8 pending: HarvestAisleSweep, HarvestStripLeaves, JunctionForecourtLeaves, ProduceForecourtWash, ProduceRackSweep, SawyerForecourtLeaves, TownHallForecourtLeaves, TownHallSweep) | ✅ pass | 0 offers of one in 847250 picks; 0 calls of one rung |

## 6. A save like Julie's, every call declined (20000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 70% | 22.4% | 9.9–15.6% | 1.95× (Collins) | 2 |
| Gameplay's Studio save (the six others met, one job each) | 70% | 23.6% | 12.4–13.1% | 1.96× (Collins) | 2 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 16 | Collins 3.8%, 2.00× | Grant 3.8%, 2.00× | Rivera 0.3%, 0.18× |
| Westbridge | 7 | Bennett 17.5%, 1.75× | Becker 8.7%, 0.87× | Sawyer 8.7%, 0.87× |

