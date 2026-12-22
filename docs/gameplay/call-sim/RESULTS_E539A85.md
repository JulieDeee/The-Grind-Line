# Call-selection simulation: rules at e539a85

Source: e539a85 (HEAD e539a85). Level 11. Version 6 window on: true. 1000 calls a profile; 2000 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 138. CallService.offersFor gives 64 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **43**: 11 Maplewood, 32 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 32 in 43 = 74%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 63 |
| can ring | 64 |
| job above the player's level | 9 |
| pending: its pay and XP wait for Julie | 2 |

Maplewood jobs that can ring: CenterGardening, FencePainting, GroundsGardening, GroundsMowing, HardwareRoute, HomeCleaning, HouseCleaning, LeafBlowing, MixedRoute, PressureWashing, WindowCleaning.

**Westbridge, job by job:**

| Customer | Job | Level | Can ring? |
|---|---|---|---|
| Becker (Harvest Foods) | DryGoodsRun | 12 | job above the player's level |
| Becker (Harvest Foods) | HarvestAisleSweep | 11 | yes |
| Becker (Harvest Foods) | HarvestCrossAisleSweep | 11 | yes |
| Becker (Harvest Foods) | HarvestLotCleanup | 11 | yes |
| Becker (Harvest Foods) | HarvestServiceWash | 11 | yes |
| Becker (Harvest Foods) | HarvestStripLeaves | 11 | yes |
| Becker (Harvest Foods) | KitchenSupply | 12 | job above the player's level |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallPorticoWash | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | yes |
| Chen (Star Laundry) | GarmentCollection | 12 | job above the player's level |
| Dawson (Westbridge Travel Center) | ForecourtWash | 11 | yes |
| Delgado (Precision Auto Spa) | ContractDetail | 11 | yes |
| Delgado (Precision Auto Spa) | ExteriorDetail | 11 | yes |
| Ellis (Westbridge Auto Service) | ServiceDetail | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionForecourtLeaves | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionOfficeWindows | 11 | pending: its pay and XP wait for Julie |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Jensen (Motor Row Collision & Recovery) | CollectionDetail | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceLotCleanup | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceStagingSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceWindows | 11 | pending: its pay and XP wait for Julie |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | job above the player's level |
| Quinn (Premier Automotive) | ShowroomDetail | 11 | yes |
| Sawyer (Sawyer Lumber) | HartwellRestock | 12 | job above the player's level |
| Sawyer (Sawyer Lumber) | SawyerCarParkCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashNorth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashSouth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStaffLotCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | YardCleanup | 11 | yes |
| Turner (Westbridge Commercial Motors) | FleetDetail | 11 | yes |
| Vasquez (Brightwater Linen) | LinenDelivery | 12 | job above the player's level |
| Young (Economy Motors) | LotDetail | 11 | yes |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 41 | 2 |
| Bike, nothing fitted | 0 | 41 | 2 |
| Bike and basket | 2 | 42 | 1 |
| Bike, basket and panniers | 4 | 43 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 70% (705 of 1000) | 43 (11 + 32) | 27 (12) | 0% | 2% | 2 | 1 | 4 | 20 |
| P2 | Settled: no bike (no cargo), accepts every call | 69% (688 of 1000) | 41 (9 + 32) | 28 (12) | 0% | 5% | 2 | 1 | 5 | 20 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 69% (690 of 1000) | 41 (9 + 32) | 28 (12) | 0% | 5% | 2 | 1 | 4 | 19 |
| P4 | Settled: bike with the basket only | 74% (741 of 1000) | 42 (10 + 32) | 28 (12) | 0% | 3% | 2 | 1 | 4 | 20 |
| P5 | Settled: standing in Westbridge at the start | 70% (698 of 1000) | 43 (11 + 32) | 28 (12) | 0% | 4% | 3 | 1 | 5 | 19 |
| P6 | Settled: declines every Maplewood call | 72% (723 of 1000) | 43 (11 + 32) | 28 (12) | 0% | 2% | 2 | 1 | 5 | 28 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 70% (705 of 1000) | 43 (11 + 32) | 28 (12) | 0% | 3% | 2 | 1 | 5 | 25 |
| P8 | Settled: on the Cleaning course | 72% (719 of 1000) | 43 (11 + 32) | 28 (12) | 0% | 4% | 2 | 1 | 5 | 19 |
| P9 | Settled: Preferred Work Landscaping | 70% (699 of 1000) | 43 (11 + 32) | 28 (12) | 0% | 4% | 2 | 1 | 5 | 18 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 70% (695 of 1000) | 43 (11 + 32) | 28 (12) | 0% | 4% | 2 | 1 | 5 | 19 |
| P11 | Just reached Level 11, declines every Maplewood call | 72% (724 of 1000) | 43 (11 + 32) | 27 (12) | 0% | 2% | 2 | 1 | 4 | 27 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 68% (678 of 1000) | 43 (11 + 32) | 28 (12) | 0% | 3% | 2 | 1 | 7 | 27 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 68% (685 of 1000) | 47 (6 + 41) | 30 (16) | 0% | 6% | 2 | 1 | 5 | 17 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Bennett 12% | Sawyer 12% | 23% | 3 | 1 |
| P2 | Sawyer 11% | Bennett 11% | 22% | 3 | 1 |
| P3 | Bennett 12% | Becker 11% | 22% | 3 | 1 |
| P4 | Bennett 12% | Becker 12% | 24% | 3 | 1 |
| P5 | Bennett 13% | Becker 11% | 23% | 3 | 1 |
| P6 | Becker 12% | Sawyer 12% | 24% | 3 | 1 |
| P7 | Becker 11% | Bennett 11% | 23% | 3 | 1 |
| P8 | Sawyer 14% | Becker 14% | 28% | 3 | 1 |
| P9 | Bennett 18% | Ortiz 12% | 30% | 3 | 1 |
| P10 | Bennett 12% | Ortiz 12% | 24% | 3 | 1 |
| P11 | Becker 12% | Bennett 12% | 24% | 3 | 1 |
| P12 | Ortiz 12% | Bennett 11% | 24% | 3 | 1 |
| P13 | Ortiz 9% | Bennett 8% | 17% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | CollectionDetail | ContractDetail | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | HarvestAisleSweep | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestServiceWash | HarvestStripLeaves | JunctionForecourtLeaves | LotDetail | ProduceForecourtWash | ProduceLotCleanup | ProduceRackSweep | ProduceStagingSweep | SawyerCarParkCleanup | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStaffLotCleanup | ServiceDetail | ShowroomDetail | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | WarehouseSweep | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 10 | 46 | 46 | 8 | 46 | 19 | 18 | 17 | 17 | 17 | 17 | 44 | 9 | 21 | 19 | 19 | 19 | 20 | 20 | 20 | 19 | 19 | 10 | 8 | 17 | 24 | 23 | 23 | 23 | 24 | 44 | 19 |
| P2 | 9 | 44 | 41 | 5 | 45 | 19 | 17 | 19 | 18 | 17 | 17 | 44 | 14 | 20 | 20 | 19 | 20 | 19 | 19 | 19 | 18 | 18 | 10 | 7 | 18 | 21 | 21 | 23 | 22 | 22 | 44 | 19 |
| P3 | 6 | 44 | 45 | 4 | 45 | 21 | 18 | 18 | 17 | 17 | 18 | 45 | 12 | 22 | 20 | 22 | 21 | 17 | 16 | 15 | 15 | 15 | 11 | 12 | 18 | 24 | 22 | 23 | 23 | 23 | 45 | 16 |
| P4 | 9 | 45 | 45 | 7 | 45 | 23 | 20 | 21 | 20 | 19 | 20 | 44 | 11 | 23 | 24 | 24 | 23 | 19 | 19 | 19 | 18 | 18 | 10 | 10 | 20 | 24 | 26 | 25 | 23 | 23 | 45 | 19 |
| P5 | 9 | 45 | 45 | 9 | 44 | 20 | 17 | 18 | 18 | 18 | 19 | 44 | 7 | 20 | 20 | 20 | 22 | 16 | 16 | 17 | 15 | 16 | 10 | 9 | 17 | 26 | 25 | 25 | 26 | 25 | 43 | 17 |
| P6 | 13 | 43 | 44 | 9 | 44 | 22 | 20 | 21 | 20 | 20 | 20 | 44 | 9 | 23 | 24 | 22 | 23 | 19 | 19 | 21 | 20 | 19 | 3 | 11 | 21 | 21 | 21 | 22 | 21 | 20 | 44 | 20 |
| P7 | 11 | 45 | 45 | 9 | 44 | 21 | 19 | 19 | 19 | 19 | 19 | 44 | 9 | 20 | 20 | 21 | 20 | 18 | 19 | 18 | 19 | 18 | 9 | 6 | 19 | 23 | 22 | 23 | 23 | 21 | 44 | 19 |
| P8 | 13 | 28 | 29 | 9 | 20 | 46 | 19 | 20 | 18 | 19 | 47 | 50 | 14 | 18 | 20 | 19 | 20 | 19 | 18 | 19 | 49 | 20 | 9 | 7 | 19 | 25 | 23 | 25 | 19 | 21 | 19 | 18 |
| P9 | 5 | 23 | 22 | 9 | 26 | 57 | 10 | 10 | 10 | 10 | 57 | 59 | 5 | 15 | 15 | 15 | 14 | 11 | 12 | 11 | 58 | 10 | 6 | 2 | 9 | 22 | 59 | 57 | 21 | 22 | 25 | 12 |
| P10 | 8 | 45 | 43 | 11 | 44 | 24 | 16 | 16 | 16 | 17 | 16 | 44 | 4 | 24 | 24 | 24 | 23 | 15 | 15 | 15 | 16 | 16 | 9 | 15 | 16 | 23 | 24 | 24 | 24 | 25 | 44 | 15 |
| P11 | 11 | 42 | 42 | 14 | 42 | 23 | 20 | 20 | 20 | 20 | 20 | 43 | 8 | 23 | 23 | 24 | 25 | 18 | 19 | 19 | 20 | 20 | 8 | 1 | 20 | 24 | 24 | 24 | 23 | 24 | 41 | 19 |
| P12 | 12 | 38 | 37 | 9 | 37 | 24 | 17 | 17 | 17 | 17 | 17 | 39 | 9 | 25 | 24 | 24 | 25 | 19 | 19 | 18 | 18 | 19 | 5 | 5 | 17 | 23 | 23 | 22 | 22 | 23 | 39 | 18 |
| P13 | 4 | 35 | 34 | 6 | 34 | 15 | 11 | 12 | 10 | 10 | 10 | 26 | 1 | 15 | 14 | 14 | 15 | 12 | 11 | 12 | 12 | 12 | 14 | 10 | 10 | 16 | 16 | 17 | 17 | 17 | 27 | 12 |

**P1, calls by job:** ContractDetail 46, ExteriorDetail 46, ForecourtWash 46, HomeCleaning 46, HouseCleaning 45, FencePainting 44, JunctionForecourtLeaves 44, PressureWashing 44, WarehouseSweep 44, HardwareRoute 24, TownHallDocuments 24, TownHallSweep 24, TownHallForecourtLeaves 23, TownHallLawn 23, TownHallPorticoWash 23, MixedRoute 21, ProduceForecourtWash 21, SawyerCarParkCleanup 20, SawyerCarParkWashNorth 20, SawyerCarParkWashSouth 20, FrontageLeaves 19, ProduceLotCleanup 19, ProduceRackSweep 19, ProduceStagingSweep 19, SawyerForecourtLeaves 19, SawyerStaffLotCleanup 19, YardCleanup 19, HarvestAisleSweep 18, HarvestCrossAisleSweep 17, HarvestLotCleanup 17, HarvestServiceWash 17, HarvestStripLeaves 17, StorefrontWindows 17, GroundsGardening 16, LeafBlowing 16, GroundsMowing 15, CenterGardening 12, WindowCleaning 12, CollectionDetail 10, ServiceDetail 10, LotDetail 9, FleetDetail 8, ShowroomDetail 8.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 70% | 3072 |
| P2 | 1000 | 69% | 3059 |
| P3 | 1000 | 69% | 3118 |
| P4 | 1000 | 74% | 3063 |
| P5 | 1000 | 70% | 3106 |
| P6 | 723 | 100% | 2171 |
| P7 | 722 | 71% | 2393 |
| P8 | 1000 | 72% | 3184 |
| P9 | 1000 | 70% | 3409 |
| P10 | 1000 | 70% | 3121 |
| P11 | 724 | 100% | 2185 |
| P12 | 711 | 95% | 2197 |
| P13 | 1000 | 68% | 3474 |

**P10, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Delgado at 13 min, Becker at 18 min, Dawson at 22 min, Ellis at 33 min, Jensen at 33 min, Quinn at 33 min, Turner at 33 min, Young at 33 min.

**P11, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 39 min, Jensen at 39 min, Quinn at 39 min, Turner at 39 min, Young at 39 min.

**P12, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 39 min, Jensen at 39 min, Quinn at 39 min, Turner at 39 min, Young at 39 min.

## 3. 2000 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 35.2 (31–39) | 25.9 | 9.3 | 62.2% | 153 |
| S2. Accepts every call, on the Cleaning course | 34.9 (31–39) | 25.6 | 9.4 | 73.8% | 157 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 35.2 (31–39) | 25.5 | 9.7 | 63.0% | 116 |
| S4. Settled save (everyone met), accepts every call | 35.1 (31–39) | 24.3 | 10.8 | 81.3% | 152 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 35.2 (31–39) | 26.1 | 9.2 | 56.4% | 112 |
| S6. Julie's way, every Maplewood call declined | 35.4 (31–39) | 26.1 | 9.3 | 57.0% | 107 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 34.2 (30–38) | 23.9 | 10.3 | 75.6% | 107 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 50 | 0.4% | 45 | 0.0% | 0.0% | 0.3% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 50 | 2.4% | 45 | 0.0% | 0.0% | 1.4% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 50 | 0.4% | 44 | 0.0% | 0.0% | 0.1% |
| S4. Settled save (everyone met), accepts every call | 0.1% | 50 | 0.1% | 50 | 0.0% | 0.0% | 0.1% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 50 | 0.4% | 43 | 0.0% | 0.0% | 0.1% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 50 | 0.4% | 43 | 0.0% | 0.0% | 0.1% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 50 | 1.0% | 42 | 0.0% | 0.0% | 0.5% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 2.1% | 21.6% | 15.5% | 7.3% | 3.0 | 1 | 33 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 1.9% | 13.1% | 15.3% | 9.8% | 3.0 | 1 | 32 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 1.6% | 24.5% | 15.8% | 7.3% | 3.0 | 1 | 33 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 0.5% | 11.8% | 15.1% | 7.4% | 3.0 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 3.7% | 27.8% | 15.7% | 7.3% | 3.0 | 1 | 33 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 3.5% | 26.4% | 15.7% | 7.3% | 3.0 | 1 | 32 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 7.0% | 18.7% | 15.2% | 7.9% | 3.0 | 1 | 34 (100.0%) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (28 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 28 | HarvestCrossAisleSweep 74.9% | HarvestServiceWash 74.9% | 0 / 0 / 8 | 3; 4; 6 | 84.0% | 97.9% | 5: Ellis 46.4% – Jensen 49.9% |
| S2. Accepts every call, on the Cleaning course | 28 | HarvestServiceWash 73.3% | StorefrontWindows 74.6% | 0 / 0 / 9 | 3; 4; 8 | 64.1% | 86.0% | 5: Ellis 53.5% – Young 55.6% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 28 | HarvestServiceWash 72.1% | HarvestStripLeaves 72.2% | 0 / 0 / 7 | 3; 4; 5 | 89.3% | 98.0% | 5: Turner 41.8% – Young 45.2% |
| S4. Settled save (everyone met), accepts every call | 28 | SawyerCarParkWashNorth 72.4% | SawyerForecourtLeaves 73.0% | 0 / 0 / 12 | 3; 4; 6 | 76.5% | 98.5% | 5: Ellis 43.5% – Young 45.9% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 28 | HarvestServiceWash 77.1% | HarvestLotCleanup 77.3% | 0 / 0 / 5 | 3; 3; 5 | 90.1% | 97.8% | 5: Young 43.0% – Jensen 47.9% |
| S6. Julie's way, every Maplewood call declined | 28 | HarvestServiceWash 76.6% | HarvestAisleSweep 77.3% | 0 / 0 / 6 | 3; 4; 5 | 89.0% | 98.0% | 5: Jensen 44.2% – Young 47.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 25 | HarvestServiceWash 76.2% | HarvestLotCleanup 78.1% | 0 / 0 / 5 | 3; 4; 6 | 74.0% | 97.8% | 5: Jensen 50.2% – Young 53.1% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| HarvestCrossAisleSweep | 1 | 74.9% | 73.8% | 77.8% |
| HarvestServiceWash | 1 | 74.9% | 73.2% | 77.1% |
| HarvestAisleSweep | 1 | 75.0% | 74.2% | 78.1% |
| HarvestStripLeaves | 1 | 76.3% | 75.6% | 78.1% |
| HarvestLotCleanup | 1 | 76.7% | 74.8% | 77.3% |
| StorefrontWindows | 1 | 78.8% | 74.8% | 80.0% |
| SawyerCarParkWashSouth | 1 | 79.4% | 75.0% | 82.0% |
| SawyerCarParkWashNorth | 1 | 79.5% | 72.4% | 82.3% |
| SawyerForecourtLeaves | 1 | 80.2% | 73.0% | 83.5% |
| YardCleanup | 1 | 80.5% | 73.6% | 83.6% |
| SawyerStaffLotCleanup | 1 | 83.2% | 74.9% | 84.9% |
| SawyerCarParkCleanup | 1 | 84.0% | 75.1% | 83.7% |
| TownHallPorticoWash | 1 | 88.5% | 81.3% | 90.2% |
| TownHallForecourtLeaves | 1 | 89.2% | 81.2% | 91.0% |
| ProduceForecourtWash | 1 | 89.8% | 80.8% | 90.7% |
| TownHallSweep | 1 | 90.0% | 82.2% | 90.3% |
| ProduceRackSweep | 1 | 90.1% | 81.2% | 91.6% |
| ProduceStagingSweep | 1 | 90.3% | 83.8% | 90.1% |
| ProduceLotCleanup | 1 | 90.5% | 82.8% | 91.4% |
| FrontageLeaves | 1 | 90.9% | 82.8% | 92.7% |
| TownHallLawn | 1 | 91.6% | 82.3% | 91.8% |
| WarehouseSweep | 1 | 97.8% | 98.5% | 98.4% |
| ContractDetail | 1 | 98.0% | 98.6% | 97.5% |
| JunctionForecourtLeaves | 1 | 98.0% | 98.2% | 97.9% |
| ExteriorDetail | 1 | 98.0% | 98.2% | 97.7% |
| ForecourtWash | 1 | 98.7% | 99.4% | 98.5% |
| DealerDetails | 5 | 99.6% | 99.8% | 99.5% |
| TownHallDocuments | 1 | 100.0% | 81.2% | 100.0% |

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
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 97.4% | 100.0% | – | – | 2.2% | – |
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

**16 of 19 pass.**

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job type rings (at least 20 times in each Level 11 1,000-call profile; a family is one job type) | ❌ fail | fewest: 9 (StorefrontWindows in P9); the fewest one job of a shared type: 1 (ShowroomDetail in P11) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 68% (P12) to 74% (P4) |
| R3 | In 9 of 10 fifty-call sessions (S1, S4, S5): every built Westbridge job type rings, and the busiest gets at most twice the average | ❌ fail | S1: 2% and 22%; S4: 1% and 12%; S5: 4% and 28%; the lowest job type rings in 75% (S1), 72% (S4), 77% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 0.5%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 26% (P4); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 69%, P3 69%; Cleaning 48% of P8's calls (55% in P1); Landscaping 50% of P9's (20% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | -1.8 and +0.2 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 33 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Sawyer in P13, Westbridge), in 549 picks; over 1000-call sessions 2.51× (Foster in P2, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 5.85× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer calls, in 9 of 10 fifty-call sessions (S1, S5) | ❌ fail | S1 0%, S5 0%; every customer with a job of their own: S1 98%, S5 98% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ✅ pass | FC-A 100%, FC-E 100%, FC-F 100% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ✅ pass | FC-B 100%; FC-C 100%; FC-H 100%; FC-I 100%; after a second decline, as the third call again in 0% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ✅ pass | FC-E 100%, FC-F 100% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 2% of runs |
| W1 | Nothing pending is ever offered or rung (2 pending: JunctionOfficeWindows, ProduceWindows) | ✅ pass | 0 offers of one in 847250 picks; 0 calls of one rung |

## 6. A save like Julie's, every call declined (20000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 65% | 15.4% | 1.1–15.6% | 2.15× (Collins) | 2 |
| Gameplay's Studio save (the six others met, one job each) | 65% | 15.4% | 1.1–15.6% | 2.23× (Collins) | 2 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 16 | Alvarez 3.8%, 2.00× | Foster 3.8%, 2.00× | Rivera 0.3%, 0.18× |
| Westbridge | 12 | Becker 11.7%, 2.00× | Ortiz 11.7%, 2.00× | Turner 0.8%, 0.13× |

