# Call-selection simulation: rules at 81a31c7

Source: a clean checkout of 81a31c7 (HEAD 81a31c7). Level 11. Version 6 window on: true. 1000 calls a profile; 2000 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 164. CallService.offersFor gives 66 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **45**: 11 Maplewood, 34 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 34 in 45 = 76%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 63 |
| can ring | 66 |
| job above the player's level | 15 |
| pending: its pay and XP wait for Julie | 20 |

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
| Becker (Harvest Foods) | KitchenIngredients | 11 | pending: its pay and XP wait for Julie |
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
| Dawson (Westbridge Travel Center) | TravelCenterLawn | 11 | pending: its pay and XP wait for Julie |
| Dawson (Westbridge Travel Center) | TravelCenterShopSweep | 11 | pending: its pay and XP wait for Julie |
| Dawson (Westbridge Travel Center) | TravelCenterWalkLeaves | 11 | pending: its pay and XP wait for Julie |
| Dawson (Westbridge Travel Center) | TravelCenterWindows | 11 | pending: its pay and XP wait for Julie |
| Delgado (Precision Auto Spa) | ContractDetail | 11 | yes |
| Delgado (Precision Auto Spa) | ExteriorDetail | 11 | yes |
| Delgado (Precision Auto Spa) | SpaBaySweep | 11 | pending: its pay and XP wait for Julie |
| Delgado (Precision Auto Spa) | SpaBirchLeaves | 11 | pending: its pay and XP wait for Julie |
| Delgado (Precision Auto Spa) | SpaWindows | 11 | pending: its pay and XP wait for Julie |
| Ellis (Westbridge Auto Service) | ServiceDetail | 11 | yes |
| Hayes (Junction Freight & Parcel) | EventSupplies | 11 | pending: its pay and XP wait for Julie |
| Hayes (Junction Freight & Parcel) | JunctionForecourtLeaves | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionOfficeWindows | 11 | yes |
| Hayes (Junction Freight & Parcel) | OfficeParcel | 11 | pending: its pay and XP wait for Julie |
| Hayes (Junction Freight & Parcel) | ParcelEconomy | 11 | pending: its pay and XP wait for Julie |
| Hayes (Junction Freight & Parcel) | ParcelPremier | 11 | pending: its pay and XP wait for Julie |
| Hayes (Junction Freight & Parcel) | ParcelRound | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Jensen (Motor Row Collision & Recovery) | CollectionDetail | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | job above the player's level |
| Moretti (The Copper Spoon) | EventServing | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceLotCleanup | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceOrder | 11 | pending: its pay and XP wait for Julie |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRound | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceStagingSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceWindows | 11 | yes |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | job above the player's level |
| Parker (Lakeside Event Rentals) | EventTearDown | 12 | job above the player's level |
| Quinn (Premier Automotive) | ShowroomDetail | 11 | yes |
| Sawyer (Sawyer Lumber) | AcademySupplies | 11 | pending: its pay and XP wait for Julie |
| Sawyer (Sawyer Lumber) | HardwareAutoService | 11 | pending: its pay and XP wait for Julie |
| Sawyer (Sawyer Lumber) | HartwellRestock | 12 | job above the player's level |
| Sawyer (Sawyer Lumber) | SawyerCarParkCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashNorth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashSouth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStaffLotCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStoreSweep | 11 | pending: its pay and XP wait for Julie |
| Sawyer (Sawyer Lumber) | YardCleanup | 11 | yes |
| Turner (Westbridge Commercial Motors) | FleetDetail | 11 | yes |
| Vasquez (Brightwater Linen) | LinenDelivery | 12 | job above the player's level |
| Vasquez (Brightwater Linen) | LinenRound | 12 | job above the player's level |
| Young (Economy Motors) | LotDetail | 11 | yes |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 43 | 2 |
| Bike, nothing fitted | 0 | 43 | 2 |
| Bike and basket | 2 | 44 | 1 |
| Bike, basket and panniers | 4 | 45 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 70% (704 of 1000) | 45 (11 + 34) | 28 (12) | 0% | 3% | 2 | 1 | 5 | 20 |
| P2 | Settled: no bike (no cargo), accepts every call | 71% (708 of 1000) | 43 (9 + 34) | 28 (12) | 1% | 5% | 2 | 1 | 5 | 20 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 68% (681 of 1000) | 43 (9 + 34) | 28 (12) | 1% | 5% | 2 | 1 | 5 | 20 |
| P4 | Settled: bike with the basket only | 73% (733 of 1000) | 44 (10 + 34) | 28 (12) | 0% | 2% | 2 | 1 | 5 | 20 |
| P5 | Settled: standing in Westbridge at the start | 68% (685 of 1000) | 45 (11 + 34) | 28 (12) | 0% | 3% | 2 | 1 | 7 | 20 |
| P6 | Settled: declines every Maplewood call | 69% (690 of 1000) | 45 (11 + 34) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 30 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 72% (717 of 1000) | 45 (11 + 34) | 28 (12) | 0% | 3% | 2 | 1 | 4 | 26 |
| P8 | Settled: on the Cleaning course | 74% (742 of 1000) | 45 (11 + 34) | 28 (12) | 0% | 4% | 2 | 1 | 6 | 19 |
| P9 | Settled: Preferred Work Landscaping | 68% (683 of 1000) | 45 (11 + 34) | 28 (12) | 0% | 4% | 2 | 1 | 5 | 18 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 69% (689 of 1000) | 45 (11 + 34) | 28 (12) | 1% | 3% | 2 | 1 | 7 | 20 |
| P11 | Just reached Level 11, declines every Maplewood call | 70% (696 of 1000) | 45 (11 + 34) | 28 (12) | 0% | 3% | 2 | 1 | 5 | 30 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 69% (694 of 1000) | 45 (11 + 34) | 27 (12) | 1% | 3% | 2 | 1 | 5 | 28 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 72% (723 of 1000) | 55 (6 + 49) | 30 (16) | 0% | 4% | 2 | 1 | 6 | 18 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Bennett 12% | Hayes 11% | 23% | 3 | 1 |
| P2 | Hayes 12% | Sawyer 12% | 23% | 3 | 1 |
| P3 | Sawyer 11% | Hayes 11% | 22% | 3 | 1 |
| P4 | Sawyer 12% | Bennett 12% | 25% | 3 | 1 |
| P5 | Bennett 12% | Hayes 11% | 23% | 3 | 1 |
| P6 | Sawyer 11% | Becker 10% | 22% | 3 | 1 |
| P7 | Becker 12% | Hayes 11% | 24% | 3 | 1 |
| P8 | Becker 14% | Sawyer 14% | 27% | 3 | 1 |
| P9 | Bennett 16% | Ortiz 11% | 28% | 3 | 1 |
| P10 | Bennett 12% | Ortiz 11% | 23% | 3 | 1 |
| P11 | Becker 12% | Hayes 11% | 24% | 3 | 1 |
| P12 | Ortiz 12% | Bennett 11% | 23% | 3 | 1 |
| P13 | Hayes 9% | Becker 9% | 18% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | CollectionDetail | ContractDetail | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | HarvestAisleSweep | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestServiceWash | HarvestStripLeaves | JunctionForecourtLeaves | JunctionOfficeWindows | LotDetail | ProduceForecourtWash | ProduceLotCleanup | ProduceRackSweep | ProduceStagingSweep | ProduceWindows | SawyerCarParkCleanup | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStaffLotCleanup | ServiceDetail | ShowroomDetail | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | WarehouseSweep | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 7 | 41 | 41 | 7 | 41 | 17 | 18 | 17 | 16 | 17 | 17 | 37 | 36 | 5 | 18 | 17 | 18 | 18 | 18 | 18 | 17 | 18 | 19 | 16 | 12 | 9 | 18 | 23 | 24 | 23 | 24 | 23 | 37 | 17 |
| P2 | 8 | 41 | 38 | 12 | 41 | 16 | 17 | 18 | 19 | 18 | 18 | 40 | 39 | 8 | 16 | 16 | 16 | 17 | 17 | 19 | 20 | 19 | 19 | 19 | 4 | 9 | 19 | 21 | 21 | 22 | 21 | 21 | 40 | 19 |
| P3 | 3 | 39 | 41 | 9 | 41 | 15 | 17 | 18 | 16 | 17 | 17 | 37 | 38 | 8 | 15 | 14 | 14 | 15 | 15 | 19 | 19 | 19 | 18 | 19 | 10 | 10 | 16 | 22 | 20 | 21 | 21 | 22 | 37 | 19 |
| P4 | 8 | 39 | 38 | 9 | 39 | 17 | 20 | 21 | 20 | 20 | 19 | 33 | 34 | 11 | 18 | 19 | 19 | 18 | 19 | 21 | 22 | 20 | 21 | 20 | 6 | 5 | 20 | 25 | 25 | 24 | 24 | 25 | 33 | 21 |
| P5 | 3 | 41 | 41 | 11 | 40 | 16 | 16 | 17 | 16 | 16 | 17 | 35 | 36 | 8 | 17 | 17 | 16 | 15 | 16 | 16 | 16 | 17 | 17 | 16 | 7 | 10 | 16 | 26 | 25 | 24 | 25 | 23 | 36 | 17 |
| P6 | 9 | 42 | 42 | 4 | 42 | 16 | 18 | 17 | 17 | 17 | 18 | 35 | 35 | 9 | 16 | 17 | 17 | 15 | 16 | 19 | 18 | 18 | 20 | 18 | 8 | 13 | 18 | 21 | 21 | 21 | 20 | 21 | 34 | 18 |
| P7 | 7 | 41 | 41 | 7 | 41 | 17 | 21 | 20 | 20 | 22 | 21 | 37 | 37 | 8 | 19 | 17 | 17 | 17 | 19 | 18 | 18 | 17 | 17 | 18 | 10 | 9 | 20 | 21 | 22 | 21 | 21 | 21 | 37 | 18 |
| P8 | 16 | 36 | 37 | 9 | 18 | 46 | 18 | 16 | 17 | 17 | 50 | 51 | 17 | 7 | 17 | 17 | 17 | 19 | 17 | 18 | 18 | 16 | 49 | 18 | 12 | 7 | 18 | 26 | 24 | 24 | 18 | 17 | 18 | 17 |
| P9 | 3 | 20 | 20 | 6 | 22 | 58 | 10 | 9 | 10 | 11 | 58 | 58 | 22 | 4 | 11 | 10 | 12 | 12 | 11 | 11 | 11 | 11 | 58 | 10 | 5 | 4 | 10 | 16 | 58 | 56 | 17 | 17 | 21 | 11 |
| P10 | 8 | 35 | 35 | 7 | 37 | 19 | 17 | 16 | 18 | 18 | 18 | 35 | 35 | 11 | 18 | 19 | 19 | 18 | 18 | 17 | 17 | 17 | 17 | 17 | 7 | 5 | 17 | 24 | 25 | 25 | 24 | 25 | 34 | 17 |
| P11 | 7 | 38 | 38 | 7 | 38 | 16 | 21 | 21 | 21 | 20 | 22 | 38 | 39 | 9 | 15 | 16 | 17 | 15 | 16 | 18 | 18 | 18 | 17 | 19 | 8 | 7 | 20 | 20 | 21 | 20 | 21 | 20 | 37 | 18 |
| P12 | 10 | 40 | 41 | 7 | 41 | 20 | 17 | 17 | 16 | 17 | 17 | 34 | 33 | 6 | 19 | 20 | 19 | 19 | 19 | 18 | 18 | 17 | 16 | 18 | 8 | 9 | 17 | 22 | 22 | 23 | 22 | 22 | 33 | 17 |
| P13 | 8 | 26 | 27 | 6 | 27 | 11 | 13 | 10 | 11 | 11 | 11 | 20 | 19 | 7 | 10 | 10 | 11 | 11 | 12 | 13 | 11 | 13 | 11 | 13 | 2 | 4 | 11 | 13 | 17 | 16 | 16 | 16 | 20 | 13 |

**P1, calls by job:** HouseCleaning 45, FencePainting 44, PressureWashing 44, HomeCleaning 42, ContractDetail 41, ExteriorDetail 41, ForecourtWash 41, JunctionForecourtLeaves 37, WarehouseSweep 37, JunctionOfficeWindows 36, TownHallForecourtLeaves 24, TownHallPorticoWash 24, TownHallDocuments 23, TownHallLawn 23, TownHallSweep 23, HardwareRoute 21, MixedRoute 21, SawyerForecourtLeaves 19, HarvestAisleSweep 18, ProduceForecourtWash 18, ProduceRackSweep 18, ProduceStagingSweep 18, ProduceWindows 18, SawyerCarParkCleanup 18, SawyerCarParkWashSouth 18, StorefrontWindows 18, FrontageLeaves 17, GroundsGardening 17, GroundsMowing 17, HarvestCrossAisleSweep 17, HarvestServiceWash 17, HarvestStripLeaves 17, ProduceLotCleanup 17, SawyerCarParkWashNorth 17, YardCleanup 17, HarvestLotCleanup 16, LeafBlowing 16, SawyerStaffLotCleanup 16, WindowCleaning 15, CenterGardening 14, ServiceDetail 12, ShowroomDetail 9, CollectionDetail 7, FleetDetail 7, LotDetail 5.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 70% | 3012 |
| P2 | 1000 | 71% | 2956 |
| P3 | 1000 | 68% | 2975 |
| P4 | 1000 | 73% | 2980 |
| P5 | 1000 | 68% | 3023 |
| P6 | 690 | 100% | 2011 |
| P7 | 722 | 72% | 2312 |
| P8 | 1000 | 74% | 3142 |
| P9 | 1000 | 68% | 3360 |
| P10 | 1000 | 69% | 3001 |
| P11 | 696 | 100% | 2013 |
| P12 | 726 | 96% | 2144 |
| P13 | 1000 | 72% | 3276 |

**P10, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Delgado at 13 min, Dawson at 18 min, Becker at 24 min, Ellis at 33 min, Jensen at 33 min, Quinn at 33 min, Turner at 33 min, Young at 33 min.

**P11, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 39 min, Jensen at 39 min, Quinn at 39 min, Turner at 39 min, Young at 39 min.

**P12, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Delgado at 16 min, Dawson at 30 min, Ellis at 36 min, Jensen at 36 min, Quinn at 36 min, Turner at 36 min, Young at 36 min.

## 3. 2000 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 35.2 (31–39) | 26.9 | 8.3 | 49.1% | 150 |
| S2. Accepts every call, on the Cleaning course | 34.9 (31–39) | 26.2 | 8.7 | 72.2% | 154 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 35.2 (31–39) | 26.5 | 8.7 | 48.8% | 114 |
| S4. Settled save (everyone met), accepts every call | 34.9 (31–39) | 25.2 | 9.7 | 68.2% | 148 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 35.2 (31–39) | 27.1 | 8.1 | 39.4% | 108 |
| S6. Julie's way, every Maplewood call declined | 35.2 (31–39) | 27.2 | 8.0 | 40.8% | 103 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 34.2 (30–38) | 25.1 | 9.1 | 61.5% | 103 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 50 | 0.4% | 45 | 0.0% | 0.0% | 0.1% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 50 | 2.1% | 45 | 0.0% | 0.0% | 0.9% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 50 | 0.5% | 43 | 0.0% | 0.0% | 0.0% |
| S4. Settled save (everyone met), accepts every call | 0.1% | 50 | 0.1% | 50 | 0.0% | 0.0% | 0.1% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 50 | 0.3% | 43 | 0.0% | 0.0% | 0.0% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 50 | 0.4% | 43 | 0.0% | 0.0% | 0.1% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 50 | 1.0% | 41 | 0.0% | 0.0% | 0.2% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 1.0% | 29.9% | 15.5% | 7.3% | 3.0 | 1 | 34 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 0.5% | 11.5% | 14.9% | 9.9% | 3.0 | 1 | 32 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.7% | 34.0% | 15.6% | 7.2% | 3.0 | 1 | 33 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 0.1% | 19.1% | 15.0% | 7.6% | 3.0 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 1.2% | 39.6% | 15.6% | 7.2% | 3.0 | 1 | 33 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 2.0% | 38.4% | 15.6% | 7.2% | 3.0 | 1 | 33 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 2.9% | 23.5% | 15.3% | 7.7% | 3.0 | 1 | 34 (100.0%) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (30 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 30 | HarvestServiceWash 74.9% | HarvestStripLeaves 74.9% | 0 / 0 / 9 | 3; 3; 5 | 90.8% | 97.9% | 5: Young 42.7% – Jensen 45.0% |
| S2. Accepts every call, on the Cleaning course | 30 | HarvestLotCleanup 70.2% | HarvestAisleSweep 70.6% | 0 / 0 / 18 | 3; 4; 7 | 63.8% | 81.6% | 5: Ellis 52.8% – Young 55.6% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 30 | HarvestAisleSweep 71.0% | HarvestServiceWash 71.2% | 0 / 0 / 8 | 3; 3; 5 | 95.1% | 96.2% | 5: Jensen 38.6% – Young 41.1% |
| S4. Settled save (everyone met), accepts every call | 30 | HarvestCrossAisleSweep 72.0% | ProduceForecourtWash 72.0% | 0 / 0 / 18 | 3; 4; 5 | 85.2% | 97.8% | 5: Turner 39.2% – Quinn 43.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 30 | HarvestServiceWash 74.4% | HarvestStripLeaves 75.2% | 0 / 0 / 6 | 3; 3; 5 | 94.2% | 97.2% | 5: Quinn 39.8% – Ellis 43.3% |
| S6. Julie's way, every Maplewood call declined | 30 | HarvestServiceWash 74.9% | HarvestCrossAisleSweep 75.8% | 0 / 0 / 6 | 3; 3; 5 | 94.3% | 97.1% | 5: Turner 38.8% – Young 42.5% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 27 | HarvestCrossAisleSweep 77.2% | HarvestStripLeaves 77.2% | 0 / 0 / 6 | 3; 4; 5 | 84.8% | 97.3% | 5: Ellis 46.5% – Turner 48.9% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| HarvestServiceWash | 1 | 74.9% | 72.3% | 74.4% |
| HarvestStripLeaves | 1 | 74.9% | 73.5% | 75.2% |
| HarvestAisleSweep | 1 | 75.5% | 73.1% | 77.3% |
| StorefrontWindows | 1 | 75.9% | 73.4% | 77.0% |
| HarvestLotCleanup | 1 | 75.9% | 72.9% | 77.4% |
| HarvestCrossAisleSweep | 1 | 76.3% | 72.0% | 75.9% |
| SawyerCarParkWashNorth | 1 | 78.0% | 73.0% | 81.4% |
| SawyerCarParkWashSouth | 1 | 78.6% | 73.4% | 82.2% |
| YardCleanup | 1 | 79.7% | 73.1% | 84.0% |
| SawyerStaffLotCleanup | 1 | 80.0% | 74.2% | 83.0% |
| SawyerForecourtLeaves | 1 | 80.7% | 74.2% | 84.1% |
| SawyerCarParkCleanup | 1 | 81.2% | 75.5% | 84.2% |
| ProduceRackSweep | 1 | 83.1% | 73.4% | 86.2% |
| ProduceForecourtWash | 1 | 83.2% | 72.0% | 85.2% |
| FrontageLeaves | 1 | 83.3% | 74.1% | 85.7% |
| ProduceStagingSweep | 1 | 83.6% | 75.4% | 85.0% |
| ProduceLotCleanup | 1 | 84.2% | 74.8% | 86.2% |
| ProduceWindows | 1 | 85.5% | 74.6% | 86.0% |
| TownHallPorticoWash | 1 | 89.1% | 81.6% | 89.7% |
| TownHallLawn | 1 | 89.3% | 83.0% | 91.8% |
| TownHallForecourtLeaves | 1 | 89.6% | 80.4% | 90.4% |
| TownHallSweep | 1 | 90.0% | 81.0% | 90.4% |
| WarehouseSweep | 1 | 94.0% | 95.5% | 94.3% |
| JunctionForecourtLeaves | 1 | 94.7% | 94.8% | 95.2% |
| JunctionOfficeWindows | 1 | 95.5% | 95.8% | 95.1% |
| ExteriorDetail | 1 | 97.1% | 98.4% | 96.9% |
| ContractDetail | 1 | 98.0% | 98.2% | 96.4% |
| ForecourtWash | 1 | 98.5% | 98.6% | 97.8% |
| DealerDetails | 5 | 99.5% | 98.9% | 99.0% |
| TownHallDocuments | 1 | 100.0% | 81.8% | 100.0% |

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
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 98.0% | 100.0% | – | – | 2.4% | – |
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
| R1 | Every built Westbridge job type rings (at least 20 times in each Level 11 1,000-call profile; a family is one job type) | ❌ fail | fewest: 9 (HarvestCrossAisleSweep in P9); the fewest one job of a shared type: 3 (CollectionDetail in P3) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 68% (P3) to 73% (P4) |
| R3 | In 9 of 10 fifty-call sessions (S1, S4, S5): every built Westbridge job type rings, and the busiest gets at most twice the average | ❌ fail | S1: 1% and 30%; S4: 0% and 19%; S5: 1% and 40%; the lowest job type rings in 75% (S1), 72% (S4), 74% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 0.8%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 27% (P4); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 71%, P3 68%; Cleaning 48% of P8's calls (57% in P1); Landscaping 50% of P9's (20% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | -0.1 and +1.6 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 34 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Sawyer in P13, Westbridge), in 549 picks; over 1000-call sessions 2.34× (Alvarez in P4, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 5.35× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer calls, in 9 of 10 fifty-call sessions (S1, S5) | ❌ fail | S1 0%, S5 0%; every customer with a job of their own: S1 98%, S5 97% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ✅ pass | FC-A 100%, FC-E 100%, FC-F 100% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ✅ pass | FC-B 100%; FC-C 100%; FC-H 100%; FC-I 100%; after a second decline, as the third call again in 0% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ✅ pass | FC-E 100%, FC-F 100% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 2% of runs |
| W1 | Nothing pending is ever offered or rung (20 pending: AcademyDocuments, AcademySupplies, CommunityNotices, EventSupplies, HardwareAutoService, KitchenIngredients, OfficeParcel, ParcelEconomy, ParcelPremier, ProduceOrder, SawyerStoreSweep, SpaBaySweep, SpaBirchLeaves, SpaWindows, TownHallWindows, TravelCenterCornerLeaves, TravelCenterLawn, TravelCenterShopSweep, TravelCenterWalkLeaves, TravelCenterWindows) | ✅ pass | 0 offers of one in 847250 picks; 0 calls of one rung |

## 6. A save like Julie's, every call declined (20000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 66% | 15.4% | 1.2–15.5% | 2.25× (Collins) | 2 |
| Gameplay's Studio save (the six others met, one job each) | 66% | 15.3% | 1.1–15.4% | 2.24× (Collins) | 2 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 16 | Alvarez 3.8%, 2.00× | Foster 3.8%, 2.00× | Rivera 0.3%, 0.18× |
| Westbridge | 12 | Bennett 11.7%, 2.00× | Ortiz 11.7%, 2.00× | Young 0.7%, 0.11× |

