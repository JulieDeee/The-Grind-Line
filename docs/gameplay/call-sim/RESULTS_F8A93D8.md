# Call-selection simulation: rules at f8a93d8

Source: f8a93d8 (HEAD f8a93d8). Level 11. Version 6 window on: true. 1000 calls a profile; 2000 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 120. CallService.offersFor gives 48 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **27**: 11 Maplewood, 16 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 16 in 27 = 59%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 63 |
| can ring | 48 |
| job above the player's level | 9 |

Maplewood jobs that can ring: CenterGardening, FencePainting, GroundsGardening, GroundsMowing, HardwareRoute, HomeCleaning, HouseCleaning, LeafBlowing, MixedRoute, PressureWashing, WindowCleaning.

**Westbridge, job by job:**

| Customer | Job | Level | Can ring? |
|---|---|---|---|
| Becker (Harvest Foods) | DryGoodsRun | 12 | job above the player's level |
| Becker (Harvest Foods) | HarvestAisleSweep | 11 | yes |
| Becker (Harvest Foods) | HarvestStripLeaves | 11 | yes |
| Becker (Harvest Foods) | KitchenSupply | 12 | job above the player's level |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | yes |
| Chen (Star Laundry) | GarmentCollection | 12 | job above the player's level |
| Dawson (Westbridge Travel Center) | ForecourtWash | 11 | yes |
| Delgado (Precision Auto Spa) | ExteriorDetail | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionForecourtLeaves | 11 | yes |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | yes |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | job above the player's level |
| Sawyer (Sawyer Lumber) | HartwellRestock | 12 | job above the player's level |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | 11 | yes |
| Sawyer (Sawyer Lumber) | YardCleanup | 11 | yes |
| Vasquez (Brightwater Linen) | LinenDelivery | 12 | job above the player's level |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 25 | 2 |
| Bike, nothing fitted | 0 | 25 | 2 |
| Bike and basket | 2 | 26 | 1 |
| Bike, basket and panniers | 4 | 27 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 72% (721 of 1000) | 27 (11 + 16) | 23 (7) | 0% | 3% | 2 | 1 | 6 | 17 |
| P2 | Settled: no bike (no cargo), accepts every call | 70% (698 of 1000) | 25 (9 + 16) | 23 (7) | 1% | 6% | 2 | 1 | 5 | 17 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 70% (695 of 1000) | 25 (9 + 16) | 23 (7) | 1% | 5% | 2 | 1 | 4 | 17 |
| P4 | Settled: bike with the basket only | 73% (734 of 1000) | 26 (10 + 16) | 23 (7) | 0% | 4% | 2 | 1 | 5 | 17 |
| P5 | Settled: standing in Westbridge at the start | 70% (697 of 1000) | 27 (11 + 16) | 23 (7) | 0% | 4% | 2 | 1 | 5 | 17 |
| P6 | Settled: declines every Maplewood call | 70% (701 of 1000) | 27 (11 + 16) | 22 (7) | 0% | 4% | 2 | 1 | 8 | 24 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 69% (693 of 1000) | 27 (11 + 16) | 23 (7) | 0% | 4% | 2 | 1 | 4 | 22 |
| P8 | Settled: on the Cleaning course | 70% (697 of 1000) | 27 (11 + 16) | 23 (7) | 0% | 5% | 2 | 1 | 6 | 17 |
| P9 | Settled: Preferred Work Landscaping | 73% (727 of 1000) | 27 (11 + 16) | 22 (7) | 0% | 4% | 1 | 1 | 7 | 17 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 74% (742 of 1000) | 27 (11 + 16) | 22 (7) | 0% | 3% | 2 | 1 | 7 | 17 |
| P11 | Just reached Level 11, declines every Maplewood call | 72% (722 of 1000) | 27 (11 + 16) | 23 (7) | 0% | 3% | 2 | 1 | 4 | 23 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 72% (723 of 1000) | 27 (11 + 16) | 23 (7) | 0% | 4% | 1 | 1 | 6 | 22 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 68% (678 of 1000) | 31 (6 + 25) | 25 (11) | 0% | 6% | 2 | 1 | 6 | 16 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Bennett 17% | Ortiz 14% | 31% | 3 | 1 |
| P2 | Bennett 15% | Ortiz 14% | 29% | 3 | 1 |
| P3 | Bennett 16% | Becker 13% | 30% | 3 | 1 |
| P4 | Bennett 17% | Becker 14% | 31% | 3 | 1 |
| P5 | Bennett 16% | Becker 13% | 30% | 3 | 1 |
| P6 | Bennett 18% | Ortiz 13% | 31% | 3 | 1 |
| P7 | Bennett 17% | Becker 13% | 30% | 3 | 1 |
| P8 | Bennett 16% | Ortiz 13% | 30% | 3 | 1 |
| P9 | Bennett 19% | Ortiz 14% | 32% | 3 | 1 |
| P10 | Bennett 17% | Becker 14% | 32% | 3 | 1 |
| P11 | Bennett 17% | Becker 14% | 31% | 3 | 1 |
| P12 | Bennett 18% | Ortiz 14% | 32% | 3 | 1 |
| P13 | Becker 12% | Bennett 11% | 22% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | ExteriorDetail | ForecourtWash | FrontageLeaves | HarvestAisleSweep | HarvestStripLeaves | JunctionForecourtLeaves | ProduceForecourtWash | ProduceRackSweep | SawyerForecourtLeaves | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallSweep | WarehouseSweep | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 46 | 47 | 46 | 46 | 45 | 47 | 46 | 46 | 45 | 45 | 43 | 43 | 41 | 43 | 46 | 46 |
| P2 | 46 | 46 | 45 | 44 | 44 | 46 | 44 | 46 | 46 | 44 | 38 | 39 | 39 | 38 | 47 | 46 |
| P3 | 45 | 44 | 45 | 44 | 45 | 44 | 44 | 44 | 44 | 44 | 41 | 42 | 40 | 41 | 43 | 45 |
| P4 | 47 | 47 | 45 | 46 | 48 | 48 | 47 | 48 | 48 | 48 | 42 | 41 | 42 | 42 | 47 | 48 |
| P5 | 45 | 44 | 44 | 45 | 45 | 44 | 44 | 44 | 45 | 44 | 41 | 41 | 41 | 41 | 44 | 45 |
| P6 | 45 | 46 | 43 | 43 | 43 | 44 | 45 | 44 | 44 | 43 | 44 | 43 | 44 | 44 | 43 | 43 |
| P7 | 44 | 44 | 44 | 44 | 43 | 43 | 43 | 43 | 45 | 44 | 42 | 42 | 42 | 42 | 44 | 44 |
| P8 | 47 | 44 | 46 | 42 | 46 | 46 | 44 | 43 | 46 | 43 | 39 | 39 | 40 | 44 | 44 | 44 |
| P9 | 37 | 37 | 63 | 35 | 62 | 62 | 36 | 37 | 63 | 35 | 34 | 61 | 61 | 33 | 35 | 36 |
| P10 | 49 | 48 | 48 | 47 | 47 | 47 | 46 | 48 | 46 | 48 | 44 | 43 | 43 | 44 | 48 | 46 |
| P11 | 47 | 46 | 45 | 46 | 45 | 46 | 45 | 46 | 47 | 47 | 43 | 42 | 42 | 43 | 46 | 46 |
| P12 | 46 | 45 | 45 | 44 | 45 | 45 | 46 | 45 | 46 | 45 | 45 | 45 | 45 | 44 | 46 | 46 |
| P13 | 32 | 34 | 25 | 27 | 25 | 32 | 25 | 26 | 33 | 25 | 22 | 29 | 29 | 27 | 32 | 34 |

**P1, calls by job:** ForecourtWash 47, JunctionForecourtLeaves 47, ExteriorDetail 46, FrontageLeaves 46, HarvestAisleSweep 46, ProduceForecourtWash 46, ProduceRackSweep 46, WarehouseSweep 46, YardCleanup 46, HarvestStripLeaves 45, SawyerForecourtLeaves 45, StorefrontWindows 45, TownHallDocuments 43, TownHallForecourtLeaves 43, TownHallSweep 43, FencePainting 41, TownHallLawn 41, HouseCleaning 40, PressureWashing 40, HomeCleaning 39, HardwareRoute 24, GroundsGardening 18, GroundsMowing 17, MixedRoute 16, LeafBlowing 15, WindowCleaning 15, CenterGardening 14.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 72% | 3510 |
| P2 | 1000 | 70% | 3449 |
| P3 | 1000 | 70% | 3497 |
| P4 | 1000 | 73% | 3508 |
| P5 | 1000 | 70% | 3511 |
| P6 | 701 | 100% | 2526 |
| P7 | 722 | 68% | 2690 |
| P8 | 1000 | 70% | 3528 |
| P9 | 1000 | 73% | 3631 |
| P10 | 1000 | 74% | 3501 |
| P11 | 722 | 100% | 2605 |
| P12 | 751 | 96% | 2703 |
| P13 | 1000 | 68% | 3750 |

**P10, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Delgado at 13 min, Becker at 24 min, Dawson at 30 min.

**P11, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Delgado at 16 min, Dawson at 29 min.

**P12, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min.

## 3. 2000 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 35.1 (31–39) | 16.0 | 19.1 | 99.1% | 174 |
| S2. Accepts every call, on the Cleaning course | 34.7 (31–39) | 15.8 | 18.9 | 99.8% | 175 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 35.0 (31–39) | 16.0 | 19.1 | 99.3% | 131 |
| S4. Settled save (everyone met), accepts every call | 34.9 (31–39) | 15.9 | 19.0 | 99.4% | 173 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 35.1 (31–39) | 16.0 | 19.2 | 98.8% | 132 |
| S6. Julie's way, every Maplewood call declined | 35.1 (31–39) | 16.0 | 19.1 | 98.7% | 126 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 33.7 (29–38) | 13.0 | 20.7 | 99.9% | 124 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 50 | 0.1% | 46 | 0.0% | 0.0% | 100.0% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 50 | 0.1% | 46 | 0.0% | 0.0% | 99.2% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 50 | 0.0% | 44 | 0.0% | 0.0% | 100.0% |
| S4. Settled save (everyone met), accepts every call | 0.0% | 50 | 0.1% | 50 | 0.0% | 0.0% | 99.9% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 50 | 0.1% | 44 | 0.0% | 0.0% | 99.9% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 50 | 0.0% | 44 | 0.0% | 0.0% | 100.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 50 | 100.0% | 42 | 0.0% | 0.0% | 100.0% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge jobs the session lets ring)

| Session | Every built Westbridge job rang | The busiest Westbridge job at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 97.8% | 99.0% | 16.7% | 7.4% | 3.0 | 1 | 26 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 83.9% | 95.2% | 16.3% | 9.7% | 3.0 | 1 | 26 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 96.8% | 99.3% | 17.0% | 7.3% | 3.0 | 1 | 26 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 92.8% | 99.3% | 16.2% | 7.3% | 3.0 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 97.8% | 99.2% | 16.8% | 7.2% | 3.0 | 1 | 24 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 98.0% | 99.3% | 16.9% | 7.2% | 3.0 | 1 | 24 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 99.9% | 99.9% | 16.0% | 8.0% | 3.0 | 2 | 23 (100.0%) |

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
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 100.0% | 100.0% | – | – | 4.4% | – |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |

**Declined or missed:** when the documents run comes back.

| # | Run | Runs where it was declined or missed the first time | It rang again as the third call after (two other calls between) | It rang again within 3 calls | Declined twice | After the second decline, it rang again as the third call after |
|---|---|---|---|---|---|---|
| FC-B | Just reached Level 11, declines the documents run the first time | 500 | 100.0% | 100.0% | 0 | – |
| FC-C | Just reached Level 11, misses the documents run the first time | 500 | 100.0% | 100.0% | 0 | – |
| FC-D | Just reached Level 11, declines the documents run twice | 500 | 100.0% | 100.0% | 500 | 0.0% |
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

**18 of 18 pass.**

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job rings (at least 20 times in each Level 11 1,000-call profile) | ✅ pass | fewest: 33 (TownHallSweep in P9) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 68% (P13) to 74% (P10) |
| R3 | In 9 of 10 fifty-call sessions (S1, S4, S5): every built Westbridge job rings, and the busiest gets at most twice the average | ✅ pass | S1: 98% and 99%; S4: 93% and 99%; S5: 98% and 99% |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 0.9%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 26% (P10); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 70%, P3 70%; Cleaning 48% of P8's calls (50% in P1); Landscaping 50% of P9's (33% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | -0.4 and +1.0 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 26 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Ortiz in P13, Westbridge), in 549 picks; over 1000-call sessions 2.61× (Foster in P7, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 5.55× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer calls, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ✅ pass | FC-A 100%, FC-E 100%, FC-F 100% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ✅ pass | FC-B 100%; FC-C 100%; FC-H 100%; FC-I 100%; after a second decline, as the third call again in 0% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ✅ pass | FC-E 100%, FC-F 100% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 4% of runs |

## 6. A save like Julie's, every call declined (20000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 70% | 24.3% | 6.3–18.9% | 2.04× (Collins) | 2 |
| Gameplay's Studio save (the six others met, one job each) | 70% | 24.5% | 6.3–18.9% | 2.06× (Foster) | 2 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 16 | Collins 3.8%, 2.00× | Grant 3.8%, 2.00× | Rivera 0.3%, 0.18× |
| Westbridge | 7 | Bennett 17.5%, 1.75× | Becker 13.1%, 1.31× | Delgado 4.4%, 0.44× |

