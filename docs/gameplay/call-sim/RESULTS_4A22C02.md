# Call-selection simulation: rules at 4a22c02

Source: 4a22c02 (HEAD 4a22c02). Level 11. Version 6 window on: true. 1000 calls a profile; 2000 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 157. CallService.offersFor gives 70 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **49**: 11 Maplewood, 38 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 38 in 49 = 78%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 63 |
| can ring | 70 |
| job above the player's level | 15 |
| pending: its pay and XP wait for Julie | 9 |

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
| Bennett (Westbridge Town Hall) | AcademyDocuments | 11 | pending: its pay and XP wait for Julie |
| Bennett (Westbridge Town Hall) | CommunityNotices | 11 | pending: its pay and XP wait for Julie |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallPorticoWash | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallWindows | 11 | pending: its pay and XP wait for Julie |
| Chen (Star Laundry) | CollectionRoute | 12 | job above the player's level |
| Chen (Star Laundry) | GarmentCollection | 12 | job above the player's level |
| Dawson (Westbridge Travel Center) | ForecourtWash | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterCornerLeaves | 11 | pending: its pay and XP wait for Julie |
| Dawson (Westbridge Travel Center) | TravelCenterLawn | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterShopSweep | 11 | pending: its pay and XP wait for Julie |
| Dawson (Westbridge Travel Center) | TravelCenterWindows | 11 | yes |
| Delgado (Precision Auto Spa) | ContractDetail | 11 | yes |
| Delgado (Precision Auto Spa) | ExteriorDetail | 11 | yes |
| Delgado (Precision Auto Spa) | SpaBaySweep | 11 | pending: its pay and XP wait for Julie |
| Delgado (Precision Auto Spa) | SpaBirchLeaves | 11 | pending: its pay and XP wait for Julie |
| Delgado (Precision Auto Spa) | SpaWindows | 11 | yes |
| Ellis (Westbridge Auto Service) | ServiceDetail | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionForecourtLeaves | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionOfficeWindows | 11 | yes |
| Hayes (Junction Freight & Parcel) | MotorRowParcelRound | 11 | pending: its pay and XP wait for Julie |
| Hayes (Junction Freight & Parcel) | ParcelRound | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Hayes (Junction Freight & Parcel) | WestParcelRound | 11 | pending: its pay and XP wait for Julie |
| Jensen (Motor Row Collision & Recovery) | CollectionDetail | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | job above the player's level |
| Moretti (The Copper Spoon) | EventServing | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceLotCleanup | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRound | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceStagingSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceWindows | 11 | yes |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | job above the player's level |
| Parker (Lakeside Event Rentals) | EventTearDown | 12 | job above the player's level |
| Quinn (Premier Automotive) | ShowroomDetail | 11 | yes |
| Sawyer (Sawyer Lumber) | HartwellRestock | 12 | job above the player's level |
| Sawyer (Sawyer Lumber) | SawyerCarParkCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashNorth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashSouth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStaffLotCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStoreSweep | 11 | yes |
| Sawyer (Sawyer Lumber) | YardCleanup | 11 | yes |
| Turner (Westbridge Commercial Motors) | FleetDetail | 11 | yes |
| Vasquez (Brightwater Linen) | LinenDelivery | 12 | job above the player's level |
| Vasquez (Brightwater Linen) | LinenRound | 12 | job above the player's level |
| Young (Economy Motors) | LotDetail | 11 | yes |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 47 | 2 |
| Bike, nothing fitted | 0 | 47 | 2 |
| Bike and basket | 2 | 48 | 1 |
| Bike, basket and panniers | 4 | 49 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 71% (707 of 1000) | 49 (11 + 38) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 20 |
| P2 | Settled: no bike (no cargo), accepts every call | 70% (698 of 1000) | 47 (9 + 38) | 28 (12) | 1% | 4% | 2 | 1 | 8 | 20 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 70% (696 of 1000) | 47 (9 + 38) | 28 (12) | 0% | 4% | 2 | 1 | 5 | 20 |
| P4 | Settled: bike with the basket only | 72% (718 of 1000) | 48 (10 + 38) | 28 (12) | 0% | 3% | 2 | 1 | 7 | 20 |
| P5 | Settled: standing in Westbridge at the start | 71% (711 of 1000) | 49 (11 + 38) | 28 (12) | 0% | 3% | 2 | 1 | 4 | 20 |
| P6 | Settled: declines every Maplewood call | 71% (707 of 1000) | 49 (11 + 38) | 28 (12) | 0% | 2% | 1 | 1 | 5 | 29 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 71% (714 of 1000) | 49 (11 + 38) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 26 |
| P8 | Settled: on the Cleaning course | 71% (707 of 1000) | 49 (11 + 38) | 28 (12) | 1% | 5% | 2 | 1 | 5 | 19 |
| P9 | Settled: Preferred Work Landscaping | 70% (698 of 1000) | 48 (11 + 37) | 27 (11) | 0% | 4% | 2 | 1 | 4 | 18 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 70% (696 of 1000) | 49 (11 + 38) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 20 |
| P11 | Just reached Level 11, declines every Maplewood call | 71% (709 of 1000) | 49 (11 + 38) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 29 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 68% (684 of 1000) | 49 (11 + 38) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 29 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 71% (714 of 1000) | 59 (6 + 53) | 30 (16) | 0% | 4% | 2 | 1 | 5 | 19 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Bennett 11% | Becker 11% | 22% | 3 | 1 |
| P2 | Ortiz 12% | Sawyer 11% | 23% | 3 | 1 |
| P3 | Ortiz 11% | Becker 11% | 22% | 3 | 1 |
| P4 | Sawyer 12% | Becker 11% | 24% | 3 | 1 |
| P5 | Ortiz 12% | Becker 12% | 24% | 3 | 1 |
| P6 | Bennett 12% | Becker 11% | 24% | 3 | 1 |
| P7 | Becker 12% | Ortiz 11% | 23% | 3 | 1 |
| P8 | Sawyer 12% | Ortiz 12% | 24% | 3 | 1 |
| P9 | Bennett 15% | Collins 11% | 26% | 3 | 1 |
| P10 | Bennett 12% | Ortiz 11% | 23% | 3 | 1 |
| P11 | Ortiz 12% | Becker 11% | 23% | 3 | 1 |
| P12 | Sawyer 12% | Bennett 11% | 23% | 3 | 1 |
| P13 | Bennett 9% | Sawyer 9% | 18% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | CollectionDetail | ContractDetail | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | HarvestAisleSweep | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestServiceWash | HarvestStripLeaves | JunctionForecourtLeaves | JunctionOfficeWindows | LotDetail | ProduceForecourtWash | ProduceLotCleanup | ProduceRackSweep | ProduceStagingSweep | ProduceWindows | SawyerCarParkCleanup | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStaffLotCleanup | SawyerStoreSweep | ServiceDetail | ShowroomDetail | SpaWindows | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | TravelCenterLawn | TravelCenterWindows | WarehouseSweep | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 3 | 27 | 28 | 6 | 28 | 17 | 18 | 17 | 19 | 17 | 20 | 27 | 29 | 7 | 17 | 18 | 17 | 17 | 17 | 16 | 15 | 16 | 15 | 15 | 16 | 6 | 6 | 27 | 18 | 22 | 23 | 22 | 21 | 22 | 28 | 27 | 28 | 15 |
| P2 | 4 | 27 | 26 | 3 | 27 | 19 | 17 | 17 | 19 | 18 | 18 | 26 | 26 | 7 | 20 | 20 | 19 | 21 | 20 | 15 | 16 | 16 | 16 | 15 | 16 | 7 | 5 | 27 | 18 | 18 | 19 | 20 | 20 | 20 | 27 | 26 | 27 | 16 |
| P3 | 5 | 26 | 28 | 7 | 27 | 19 | 17 | 19 | 19 | 17 | 17 | 27 | 27 | 8 | 18 | 19 | 19 | 19 | 18 | 16 | 15 | 15 | 15 | 15 | 14 | 2 | 5 | 27 | 18 | 20 | 21 | 19 | 20 | 21 | 27 | 27 | 27 | 16 |
| P4 | 3 | 27 | 27 | 6 | 26 | 17 | 19 | 20 | 18 | 18 | 18 | 27 | 28 | 8 | 18 | 17 | 17 | 18 | 17 | 17 | 18 | 18 | 18 | 18 | 17 | 6 | 4 | 29 | 19 | 21 | 22 | 21 | 22 | 21 | 27 | 26 | 27 | 18 |
| P5 | 5 | 27 | 27 | 5 | 26 | 20 | 20 | 19 | 19 | 20 | 20 | 28 | 26 | 9 | 21 | 21 | 20 | 20 | 19 | 12 | 12 | 13 | 12 | 13 | 13 | 3 | 4 | 29 | 20 | 24 | 24 | 23 | 23 | 23 | 27 | 26 | 25 | 13 |
| P6 | 6 | 26 | 24 | 6 | 25 | 18 | 19 | 18 | 19 | 19 | 18 | 25 | 26 | 2 | 19 | 17 | 19 | 20 | 18 | 16 | 16 | 15 | 15 | 15 | 16 | 6 | 7 | 26 | 20 | 25 | 25 | 24 | 24 | 24 | 24 | 24 | 26 | 15 |
| P7 | 4 | 28 | 30 | 6 | 29 | 18 | 20 | 21 | 21 | 20 | 21 | 28 | 27 | 5 | 17 | 18 | 19 | 17 | 19 | 15 | 14 | 14 | 13 | 13 | 13 | 8 | 4 | 28 | 22 | 21 | 22 | 22 | 21 | 20 | 27 | 28 | 27 | 14 |
| P8 | 12 | 25 | 25 | 11 | 16 | 43 | 15 | 16 | 15 | 14 | 42 | 42 | 14 | 7 | 16 | 15 | 15 | 15 | 16 | 14 | 13 | 14 | 43 | 14 | 13 | 5 | 8 | 15 | 16 | 21 | 21 | 19 | 16 | 15 | 42 | 15 | 16 | 13 |
| P9 | 1 | 15 | 14 | 10 | 19 | 52 | 9 | 9 | 10 | 10 | 53 | 52 | 19 | 0 | 11 | 11 | 10 | 10 | 11 | 8 | 7 | 8 | 53 | 9 | 7 | 5 | 2 | 14 | 9 | 17 | 52 | 52 | 17 | 16 | 52 | 18 | 17 | 9 |
| P10 | 3 | 26 | 25 | 7 | 26 | 19 | 16 | 16 | 16 | 16 | 15 | 25 | 25 | 8 | 18 | 19 | 19 | 20 | 19 | 16 | 15 | 17 | 15 | 16 | 15 | 5 | 4 | 27 | 16 | 24 | 23 | 24 | 24 | 23 | 26 | 27 | 25 | 16 |
| P11 | 5 | 27 | 28 | 4 | 27 | 21 | 19 | 19 | 18 | 19 | 18 | 27 | 28 | 5 | 19 | 20 | 19 | 21 | 20 | 15 | 15 | 13 | 14 | 14 | 13 | 8 | 7 | 28 | 18 | 19 | 21 | 21 | 21 | 21 | 28 | 27 | 28 | 14 |
| P12 | 7 | 25 | 24 | 3 | 25 | 17 | 18 | 18 | 17 | 17 | 16 | 25 | 25 | 5 | 17 | 18 | 17 | 18 | 17 | 18 | 17 | 17 | 16 | 16 | 18 | 7 | 4 | 25 | 17 | 22 | 22 | 20 | 23 | 21 | 26 | 24 | 25 | 17 |
| P13 | 6 | 19 | 20 | 3 | 19 | 9 | 10 | 10 | 10 | 11 | 10 | 17 | 16 | 6 | 10 | 9 | 9 | 9 | 10 | 11 | 11 | 11 | 11 | 11 | 11 | 4 | 2 | 20 | 11 | 19 | 17 | 18 | 18 | 17 | 20 | 20 | 17 | 12 |

**P1, calls by job:** HouseCleaning 44, FencePainting 43, PressureWashing 42, HomeCleaning 40, JunctionOfficeWindows 29, ExteriorDetail 28, ForecourtWash 28, TravelCenterLawn 28, WarehouseSweep 28, ContractDetail 27, JunctionForecourtLeaves 27, SpaWindows 27, TravelCenterWindows 27, HardwareRoute 25, TownHallForecourtLeaves 23, TownHallDocuments 22, TownHallLawn 22, TownHallSweep 22, TownHallPorticoWash 21, HarvestStripLeaves 20, GroundsMowing 19, HarvestLotCleanup 19, GroundsGardening 18, HarvestAisleSweep 18, LeafBlowing 18, ProduceLotCleanup 18, StorefrontWindows 18, FrontageLeaves 17, HarvestCrossAisleSweep 17, HarvestServiceWash 17, ProduceForecourtWash 17, ProduceRackSweep 17, ProduceStagingSweep 17, ProduceWindows 17, MixedRoute 16, SawyerCarParkCleanup 16, SawyerCarParkWashSouth 16, SawyerStoreSweep 16, SawyerCarParkWashNorth 15, SawyerForecourtLeaves 15, SawyerStaffLotCleanup 15, YardCleanup 15, CenterGardening 14, WindowCleaning 14, LotDetail 7, FleetDetail 6, ServiceDetail 6, ShowroomDetail 6, CollectionDetail 3.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 71% | 3003 |
| P2 | 1000 | 70% | 2958 |
| P3 | 1000 | 70% | 2985 |
| P4 | 1000 | 72% | 2948 |
| P5 | 1000 | 71% | 3007 |
| P6 | 707 | 100% | 2042 |
| P7 | 722 | 71% | 2312 |
| P8 | 1000 | 71% | 3118 |
| P9 | 1000 | 70% | 3297 |
| P10 | 1000 | 70% | 2999 |
| P11 | 709 | 100% | 2040 |
| P12 | 714 | 96% | 2096 |
| P13 | 1000 | 71% | 3166 |

**P10, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Delgado at 13 min, Dawson at 17 min, Becker at 24 min, Ellis at 33 min, Jensen at 33 min, Quinn at 33 min, Turner at 33 min, Young at 33 min.

**P11, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 39 min, Jensen at 39 min, Quinn at 39 min, Turner at 39 min, Young at 39 min.

**P12, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Delgado at 16 min, Dawson at 30 min, Ellis at 36 min, Jensen at 36 min, Quinn at 36 min, Turner at 36 min, Young at 36 min.

## 3. 2000 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 35.3 (31–39) | 28.9 | 6.4 | 21.9% | 148 |
| S2. Accepts every call, on the Cleaning course | 34.9 (31–39) | 27.1 | 7.8 | 60.6% | 153 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 35.2 (31–39) | 28.3 | 6.9 | 27.2% | 113 |
| S4. Settled save (everyone met), accepts every call | 35.0 (31–39) | 27.0 | 7.9 | 37.3% | 147 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 35.2 (31–39) | 29.0 | 6.2 | 18.1% | 107 |
| S6. Julie's way, every Maplewood call declined | 35.2 (31–39) | 29.0 | 6.2 | 20.1% | 102 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 34.2 (30–38) | 27.0 | 7.1 | 31.1% | 102 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 50 | 0.4% | 45 | 0.0% | 0.0% | 0.0% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 50 | 0.7% | 45 | 0.0% | 0.0% | 0.4% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 50 | 0.5% | 43 | 0.0% | 0.0% | 0.0% |
| S4. Settled save (everyone met), accepts every call | 0.1% | 50 | 0.3% | 50 | 0.0% | 0.0% | 0.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 50 | 0.3% | 43 | 0.0% | 0.0% | 0.0% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 50 | 0.5% | 42 | 0.0% | 0.0% | 0.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 50 | 0.7% | 41 | 0.0% | 0.0% | 0.0% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.1% | 44.9% | 14.9% | 7.1% | 3.0 | 1 | 33 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 0.0% | 11.7% | 14.1% | 9.9% | 2.9 | 1 | 32 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.1% | 43.0% | 15.0% | 7.4% | 3.0 | 1 | 33 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 0.0% | 32.9% | 14.5% | 7.4% | 3.0 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.1% | 49.1% | 14.8% | 7.3% | 3.0 | 1 | 32 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 0.1% | 46.4% | 14.8% | 7.3% | 3.0 | 1 | 32 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.4% | 44.3% | 14.6% | 7.8% | 3.0 | 1 | 33 (100.0%) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (34 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 34 | YardCleanup 72.4% | SawyerCarParkWashSouth 72.5% | 0 / 0 / 14 | 2; 3; 4 | 99.4% | 98.3% | 5: Jensen 31.6% – Turner 33.1% |
| S2. Accepts every call, on the Cleaning course | 34 | SawyerCarParkWashNorth 62.1% | HarvestServiceWash 62.5% | 8 / 13 / 23 | 3; 4; 6 | 79.3% | 98.6% | 5: Quinn 46.5% – Jensen 50.6% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 34 | HarvestServiceWash 69.4% | HarvestStripLeaves 69.5% | 0 / 3 / 13 | 2; 3; 4 | 99.4% | 98.5% | 5: Jensen 29.2% – Young 30.9% |
| S4. Settled save (everyone met), accepts every call | 34 | SawyerCarParkWashNorth 64.2% | SawyerCarParkWashSouth 64.3% | 3 / 7 / 22 | 2; 3; 4 | 99.0% | 99.0% | 5: Turner 30.0% – Quinn 31.4% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 34 | SawyerCarParkWashNorth 71.2% | SawyerCarParkWashSouth 72.5% | 0 / 0 / 13 | 2; 3; 4 | 99.3% | 98.9% | 5: Young 30.4% – Quinn 33.5% |
| S6. Julie's way, every Maplewood call declined | 34 | SawyerCarParkWashNorth 72.7% | StorefrontWindows 72.9% | 0 / 0 / 13 | 2; 3; 4 | 99.6% | 98.4% | 5: Quinn 30.3% – Ellis 32.4% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 31 | StorefrontWindows 73.8% | HarvestAisleSweep 73.9% | 0 / 0 / 13 | 2; 3; 5 | 98.2% | 98.8% | 5: Jensen 35.6% – Ellis 39.3% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| YardCleanup | 1 | 72.4% | 65.1% | 74.9% |
| SawyerCarParkWashSouth | 1 | 72.5% | 64.3% | 72.5% |
| StorefrontWindows | 1 | 72.5% | 73.8% | 74.2% |
| HarvestServiceWash | 1 | 73.0% | 72.5% | 75.0% |
| SawyerStoreSweep | 1 | 73.0% | 64.5% | 72.5% |
| SawyerCarParkWashNorth | 1 | 74.0% | 64.2% | 71.2% |
| SawyerStaffLotCleanup | 1 | 74.1% | 65.5% | 75.0% |
| SawyerForecourtLeaves | 1 | 74.2% | 65.5% | 75.0% |
| HarvestStripLeaves | 1 | 74.2% | 72.5% | 74.2% |
| HarvestCrossAisleSweep | 1 | 74.4% | 71.8% | 74.2% |
| HarvestAisleSweep | 1 | 74.6% | 73.2% | 73.7% |
| HarvestLotCleanup | 1 | 75.0% | 73.9% | 74.7% |
| SawyerCarParkCleanup | 1 | 75.0% | 66.0% | 75.8% |
| ProduceForecourtWash | 1 | 79.8% | 71.2% | 84.0% |
| ProduceStagingSweep | 1 | 81.8% | 72.9% | 83.7% |
| ProduceRackSweep | 1 | 82.3% | 70.8% | 83.7% |
| FrontageLeaves | 1 | 84.0% | 72.5% | 83.0% |
| ProduceWindows | 1 | 84.2% | 73.7% | 82.8% |
| ProduceLotCleanup | 1 | 84.9% | 74.0% | 84.0% |
| TownHallLawn | 1 | 86.6% | 78.7% | 89.1% |
| TownHallPorticoWash | 1 | 88.0% | 80.0% | 89.6% |
| TownHallForecourtLeaves | 1 | 88.1% | 78.6% | 90.3% |
| TownHallSweep | 1 | 88.1% | 80.1% | 89.1% |
| TravelCenterLawn | 1 | 90.2% | 91.7% | 90.1% |
| ForecourtWash | 1 | 90.5% | 91.5% | 87.9% |
| TravelCenterWindows | 1 | 90.8% | 91.8% | 89.8% |
| WarehouseSweep | 1 | 91.1% | 91.5% | 92.1% |
| SpaWindows | 1 | 91.3% | 91.5% | 90.8% |
| JunctionForecourtLeaves | 1 | 92.3% | 92.0% | 92.6% |
| ExteriorDetail | 1 | 92.5% | 91.5% | 91.1% |
| ContractDetail | 1 | 92.7% | 91.1% | 92.0% |
| JunctionOfficeWindows | 1 | 92.7% | 91.1% | 92.5% |
| DealerDetails | 5 | 96.2% | 96.2% | 96.0% |
| TownHallDocuments | 1 | 100.0% | 80.2% | 100.0% |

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
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 99.4% | 100.0% | – | – | 2.4% | – |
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

**18 of 19 pass.**

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job type rings (at least 10 times in each Level 11 1,000-call profile but P8, P9; a family is one job type) | ✅ pass | fewest: 12 (SawyerCarParkWashNorth in P5); in P8, P9: 7 (SawyerCarParkWashNorth in P9); the fewest one job of a shared type: 0 (LotDetail in P9) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 68% (P12) to 72% (P4) |
| R3 | Each built Westbridge job type rings in at least 60% of fifty-call sessions, and none gets more than 4 calls in 9 of 10 (S1, S4, S5) | ✅ pass | S1: lowest 72.4%, most of one type 3 (90th percentile); S4: lowest 64.2%, most of one type 3 (90th percentile); S5: lowest 71.2%, most of one type 3 (90th percentile); every job type together: 0% (S1), 0% (S4), 0% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 1.0%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 28% (P4); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 70%, P3 70%; Cleaning 48% of P8's calls (59% in P1); Landscaping 50% of P9's (22% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | +0.4 and +1.2 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 33 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Delgado in P13, Westbridge), in 549 picks; over 1000-call sessions 2.58× (Foster in P10, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 5.67× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer with a job of their own calls in 9 of 10 fifty-call sessions, and each customer sharing a job type in at least 1 of 3 (S1, S5) | ❌ fail | own job: S1 98.3%, S5 98.9%; shared type, lowest: S1 31.6%, S5 30.4%; everyone together: S1 0%, S5 0% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ✅ pass | FC-A 100%, FC-E 100%, FC-F 100% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ✅ pass | FC-B 100%; FC-C 100%; FC-H 100%; FC-I 100%; after a second decline, as the third call again in 0% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ✅ pass | FC-E 100%, FC-F 100% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 2% of runs |
| W1 | Nothing pending is ever offered or rung (9 pending: AcademyDocuments, CommunityNotices, MotorRowParcelRound, SpaBaySweep, SpaBirchLeaves, TownHallWindows, TravelCenterCornerLeaves, TravelCenterShopSweep, WestParcelRound) | ✅ pass | 0 offers of one in 847250 picks; 0 calls of one rung |

## 6. A save like Julie's, every call declined (20000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 69% | 14.1% | 1.1–14.4% | 2.24× (Collins) | 2 |
| Gameplay's Studio save (the six others met, one job each) | 69% | 14.2% | 1.1–14.3% | 2.18× (Collins) | 2 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 16 | Alvarez 3.8%, 2.00× | Foster 3.8%, 2.00× | Rivera 0.3%, 0.18× |
| Westbridge | 12 | Bennett 11.7%, 2.00× | Ortiz 11.7%, 2.00× | Young 0.5%, 0.08× |

