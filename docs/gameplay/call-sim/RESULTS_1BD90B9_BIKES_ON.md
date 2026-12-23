# Call-selection simulation: 1bd90b9 with the ten bicycle deliveries switched on (Level 11)

Source: a clean checkout of 1bd90b9, with one change in QA's scratch copy only: the ten bicycle deliveries not pending (Jobs' bikeDelivery). The Level 11 run adds each profile's delivery share (Calls.isDelivery, the cap's own test). Level 11. Version 6 window on: true. 1000 calls a profile; 2000 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 164. CallService.offersFor gives 76 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **55**: 11 Maplewood, 44 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 44 in 55 = 80%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 63 |
| can ring | 76 |
| job above the player's level | 15 |
| pending: its pay and XP wait for Julie | 10 |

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
| Becker (Harvest Foods) | KitchenIngredients | 11 | yes |
| Becker (Harvest Foods) | KitchenSupply | 12 | job above the player's level |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | AcademyDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | CommunityNotices | 11 | yes |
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
| Hayes (Junction Freight & Parcel) | EventSupplies | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionForecourtLeaves | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionOfficeWindows | 11 | yes |
| Hayes (Junction Freight & Parcel) | OfficeParcel | 11 | yes |
| Hayes (Junction Freight & Parcel) | ParcelEconomy | 11 | yes |
| Hayes (Junction Freight & Parcel) | ParcelPremier | 11 | yes |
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
| Ortiz (Westbridge Produce) | ProduceOrder | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRound | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceStagingSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceWindows | 11 | yes |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | job above the player's level |
| Parker (Lakeside Event Rentals) | EventTearDown | 12 | job above the player's level |
| Quinn (Premier Automotive) | ShowroomDetail | 11 | yes |
| Sawyer (Sawyer Lumber) | AcademySupplies | 11 | yes |
| Sawyer (Sawyer Lumber) | HardwareAutoService | 11 | yes |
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
| No bike | 0 | 53 | 2 |
| Bike, nothing fitted | 0 | 53 | 2 |
| Bike and basket | 2 | 54 | 1 |
| Bike, basket and panniers | 4 | 55 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 72% (718 of 1000) | 55 (11 + 44) | 28 (12) | 0% | 3% | 2 | 1 | 5 | 20 |
| P2 | Settled: no bike (no cargo), accepts every call | 68% (681 of 1000) | 53 (9 + 44) | 28 (12) | 0% | 5% | 2 | 1 | 6 | 20 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 68% (678 of 1000) | 53 (9 + 44) | 28 (12) | 0% | 6% | 2 | 1 | 6 | 20 |
| P4 | Settled: bike with the basket only | 71% (714 of 1000) | 54 (10 + 44) | 28 (12) | 0% | 3% | 2 | 1 | 4 | 20 |
| P5 | Settled: standing in Westbridge at the start | 72% (715 of 1000) | 55 (11 + 44) | 28 (12) | 0% | 3% | 2 | 1 | 6 | 20 |
| P6 | Settled: declines every Maplewood call | 69% (686 of 1000) | 55 (11 + 44) | 28 (12) | 0% | 3% | 2 | 1 | 5 | 31 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 71% (706 of 1000) | 55 (11 + 44) | 28 (12) | 0% | 3% | 2 | 1 | 6 | 26 |
| P8 | Settled: on the Cleaning course | 72% (718 of 1000) | 55 (11 + 44) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 20 |
| P9 | Settled: Preferred Work Landscaping | 70% (697 of 1000) | 55 (11 + 44) | 27 (12) | 0% | 4% | 2 | 1 | 5 | 18 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 72% (724 of 1000) | 55 (11 + 44) | 28 (12) | 0% | 3% | 2 | 1 | 5 | 21 |
| P11 | Just reached Level 11, declines every Maplewood call | 70% (695 of 1000) | 55 (11 + 44) | 28 (12) | 0% | 2% | 2 | 1 | 4 | 30 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 71% (714 of 1000) | 55 (11 + 44) | 28 (12) | 0% | 3% | 2 | 1 | 7 | 28 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 71% (708 of 1000) | 63 (6 + 57) | 30 (16) | 0% | 3% | 2 | 1 | 4 | 19 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Sawyer 12% | Hayes 12% | 24% | 3 | 1 |
| P2 | Sawyer 11% | Becker 11% | 22% | 3 | 1 |
| P3 | Becker 11% | Sawyer 11% | 22% | 3 | 1 |
| P4 | Hayes 12% | Ortiz 12% | 23% | 3 | 1 |
| P5 | Bennett 12% | Hayes 12% | 24% | 3 | 1 |
| P6 | Bennett 12% | Hayes 11% | 23% | 3 | 1 |
| P7 | Bennett 12% | Hayes 11% | 23% | 3 | 1 |
| P8 | Sawyer 14% | Becker 14% | 27% | 3 | 1 |
| P9 | Bennett 16% | Hayes 12% | 28% | 3 | 1 |
| P10 | Hayes 13% | Becker 12% | 24% | 3 | 1 |
| P11 | Becker 11% | Sawyer 11% | 22% | 3 | 1 |
| P12 | Hayes 12% | Becker 11% | 23% | 3 | 1 |
| P13 | Sawyer 10% | Becker 8% | 18% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | AcademyDocuments | AcademySupplies | CollectionDetail | CommunityNotices | ContractDetail | EventSupplies | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | HardwareAutoService | HarvestAisleSweep | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestServiceWash | HarvestStripLeaves | JunctionForecourtLeaves | JunctionOfficeWindows | KitchenIngredients | LotDetail | OfficeParcel | ParcelEconomy | ParcelPremier | ProduceForecourtWash | ProduceLotCleanup | ProduceOrder | ProduceRackSweep | ProduceStagingSweep | ProduceWindows | SawyerCarParkCleanup | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStaffLotCleanup | ServiceDetail | ShowroomDetail | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | WarehouseSweep | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 15 | 15 | 10 | 16 | 39 | 17 | 38 | 4 | 39 | 14 | 14 | 17 | 15 | 16 | 16 | 16 | 17 | 17 | 17 | 10 | 17 | 16 | 17 | 16 | 17 | 15 | 16 | 14 | 15 | 15 | 15 | 15 | 15 | 16 | 8 | 5 | 15 | 15 | 15 | 15 | 16 | 17 | 16 | 15 |
| P2 | 14 | 14 | 9 | 14 | 37 | 14 | 38 | 5 | 37 | 15 | 14 | 16 | 16 | 16 | 15 | 15 | 14 | 14 | 16 | 10 | 16 | 14 | 15 | 15 | 15 | 15 | 16 | 14 | 14 | 13 | 14 | 15 | 14 | 14 | 7 | 9 | 17 | 14 | 15 | 15 | 14 | 14 | 15 | 14 |
| P3 | 15 | 14 | 6 | 16 | 39 | 14 | 39 | 10 | 38 | 15 | 13 | 16 | 16 | 16 | 16 | 16 | 13 | 13 | 16 | 7 | 13 | 13 | 14 | 16 | 14 | 15 | 14 | 14 | 14 | 13 | 15 | 14 | 13 | 14 | 6 | 10 | 15 | 15 | 15 | 15 | 16 | 14 | 14 | 14 |
| P4 | 15 | 13 | 8 | 15 | 41 | 16 | 39 | 8 | 40 | 16 | 15 | 15 | 15 | 13 | 14 | 14 | 17 | 17 | 14 | 9 | 16 | 17 | 17 | 17 | 16 | 18 | 16 | 17 | 16 | 13 | 14 | 15 | 14 | 13 | 8 | 10 | 14 | 16 | 16 | 16 | 15 | 16 | 16 | 14 |
| P5 | 17 | 13 | 13 | 18 | 39 | 16 | 38 | 9 | 39 | 14 | 14 | 17 | 16 | 15 | 16 | 17 | 16 | 17 | 16 | 9 | 17 | 17 | 16 | 14 | 14 | 15 | 14 | 16 | 14 | 14 | 14 | 13 | 15 | 14 | 5 | 4 | 15 | 17 | 17 | 16 | 17 | 18 | 16 | 14 |
| P6 | 17 | 15 | 6 | 17 | 39 | 16 | 41 | 9 | 39 | 14 | 13 | 14 | 14 | 13 | 14 | 13 | 16 | 15 | 13 | 9 | 15 | 15 | 15 | 14 | 13 | 14 | 14 | 15 | 14 | 13 | 13 | 13 | 13 | 14 | 9 | 8 | 13 | 17 | 17 | 17 | 17 | 18 | 15 | 13 |
| P7 | 16 | 14 | 11 | 17 | 39 | 15 | 40 | 7 | 39 | 16 | 14 | 15 | 13 | 14 | 14 | 15 | 16 | 18 | 13 | 7 | 16 | 16 | 17 | 15 | 15 | 14 | 15 | 16 | 15 | 14 | 14 | 14 | 14 | 15 | 8 | 7 | 14 | 18 | 16 | 16 | 17 | 16 | 16 | 15 |
| P8 | 9 | 11 | 8 | 9 | 34 | 6 | 33 | 10 | 19 | 29 | 12 | 16 | 17 | 16 | 17 | 32 | 20 | 18 | 20 | 8 | 6 | 6 | 6 | 18 | 17 | 18 | 18 | 18 | 17 | 17 | 17 | 18 | 26 | 18 | 13 | 6 | 17 | 9 | 19 | 20 | 18 | 18 | 17 | 17 |
| P9 | 7 | 8 | 1 | 7 | 21 | 11 | 20 | 6 | 20 | 61 | 8 | 9 | 8 | 9 | 9 | 60 | 62 | 10 | 10 | 2 | 9 | 10 | 10 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 7 | 8 | 60 | 7 | 2 | 10 | 8 | 7 | 61 | 60 | 7 | 7 | 10 | 9 |
| P10 | 16 | 15 | 9 | 15 | 38 | 18 | 39 | 11 | 38 | 15 | 13 | 17 | 16 | 17 | 17 | 16 | 17 | 19 | 17 | 7 | 18 | 19 | 18 | 16 | 16 | 14 | 16 | 16 | 15 | 13 | 14 | 13 | 15 | 13 | 5 | 6 | 17 | 17 | 15 | 16 | 15 | 15 | 18 | 14 |
| P11 | 14 | 15 | 10 | 14 | 40 | 15 | 41 | 4 | 40 | 15 | 13 | 15 | 16 | 16 | 16 | 15 | 14 | 16 | 16 | 9 | 14 | 15 | 13 | 14 | 14 | 15 | 15 | 15 | 16 | 14 | 13 | 14 | 14 | 13 | 8 | 10 | 18 | 15 | 16 | 16 | 15 | 15 | 16 | 13 |
| P12 | 14 | 14 | 3 | 15 | 42 | 16 | 43 | 7 | 41 | 16 | 12 | 17 | 17 | 15 | 16 | 15 | 17 | 16 | 15 | 13 | 16 | 16 | 17 | 15 | 15 | 15 | 16 | 16 | 15 | 14 | 13 | 13 | 14 | 14 | 9 | 11 | 16 | 14 | 15 | 15 | 15 | 14 | 17 | 15 |
| P13 | 7 | 8 | 6 | 8 | 29 | 6 | 29 | 5 | 31 | 11 | 8 | 12 | 12 | 13 | 12 | 12 | 11 | 11 | 0 | 9 | 6 | 5 | 5 | 12 | 12 | 0 | 11 | 12 | 12 | 11 | 12 | 12 | 13 | 12 | 5 | 6 | 12 | 8 | 11 | 12 | 13 | 12 | 11 | 13 |

**P1, calls by job:** FencePainting 43, PressureWashing 43, HouseCleaning 42, HomeCleaning 41, ContractDetail 39, ForecourtWash 39, ExteriorDetail 38, HardwareRoute 24, MixedRoute 18, EventSupplies 17, HarvestAisleSweep 17, JunctionForecourtLeaves 17, JunctionOfficeWindows 17, KitchenIngredients 17, OfficeParcel 17, ParcelPremier 17, ProduceLotCleanup 17, TownHallSweep 17, CommunityNotices 16, GroundsMowing 16, HarvestLotCleanup 16, HarvestServiceWash 16, HarvestStripLeaves 16, LeafBlowing 16, ParcelEconomy 16, ProduceForecourtWash 16, ProduceRackSweep 16, SawyerStaffLotCleanup 16, TownHallPorticoWash 16, WarehouseSweep 16, AcademyDocuments 15, AcademySupplies 15, GroundsGardening 15, HarvestCrossAisleSweep 15, ProduceOrder 15, ProduceWindows 15, SawyerCarParkCleanup 15, SawyerCarParkWashNorth 15, SawyerCarParkWashSouth 15, SawyerForecourtLeaves 15, StorefrontWindows 15, TownHallDocuments 15, TownHallForecourtLeaves 15, TownHallLawn 15, YardCleanup 15, FrontageLeaves 14, HardwareAutoService 14, ProduceStagingSweep 14, CenterGardening 12, WindowCleaning 12, CollectionDetail 10, LotDetail 10, ServiceDetail 8, ShowroomDetail 5, FleetDetail 4.

**QA scratch, deliveries' share of calls:**
- P1: 216 of 1000, 21.6%
- P2: 160 of 1000, 16.0%
- P3: 158 of 1000, 15.8%
- P4: 206 of 1000, 20.6%
- P5: 220 of 1000, 22.0%
- P6: 217 of 1000, 21.7%
- P7: 214 of 1000, 21.4%
- P8: 149 of 1000, 14.9%
- P9: 122 of 1000, 12.2%
- P10: 221 of 1000, 22.1%
- P11: 205 of 1000, 20.5%
- P12: 208 of 1000, 20.8%
- P13: 235 of 1000, 23.5%

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 72% | 2936 |
| P2 | 1000 | 68% | 2938 |
| P3 | 1000 | 68% | 2934 |
| P4 | 1000 | 71% | 2933 |
| P5 | 1000 | 72% | 2950 |
| P6 | 686 | 100% | 1935 |
| P7 | 722 | 71% | 2270 |
| P8 | 1000 | 72% | 3009 |
| P9 | 1000 | 70% | 3331 |
| P10 | 1000 | 72% | 2926 |
| P11 | 695 | 100% | 1968 |
| P12 | 745 | 96% | 2119 |
| P13 | 1000 | 71% | 3197 |

**P10, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Delgado at 16 min, Dawson at 22 min, Ellis at 28 min, Jensen at 28 min, Quinn at 28 min, Turner at 28 min, Young at 28 min.

**P11, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 23 min, Jensen at 23 min, Quinn at 23 min, Turner at 23 min, Young at 23 min.

**P12, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 39 min, Jensen at 39 min, Quinn at 39 min, Turner at 39 min, Young at 39 min.

## 3. 2000 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 35.2 (31–39) | 30.3 | 4.9 | 21.9% | 146 |
| S2. Accepts every call, on the Cleaning course | 35.0 (31–39) | 29.5 | 5.5 | 28.4% | 150 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 35.2 (31–39) | 29.7 | 5.5 | 21.1% | 111 |
| S4. Settled save (everyone met), accepts every call | 35.0 (31–39) | 28.2 | 6.8 | 45.8% | 145 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 35.2 (31–39) | 30.5 | 4.7 | 17.0% | 105 |
| S6. Julie's way, every Maplewood call declined | 35.3 (31–39) | 30.6 | 4.7 | 16.4% | 100 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 34.7 (31–39) | 29.2 | 5.5 | 28.7% | 102 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 50 | 0.9% | 45 | 0.0% | 0.0% | 0.1% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 50 | 3.3% | 45 | 0.0% | 0.0% | 0.4% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 50 | 0.7% | 43 | 0.0% | 0.0% | 0.0% |
| S4. Settled save (everyone met), accepts every call | 0.1% | 50 | 0.2% | 50 | 0.0% | 0.0% | 0.1% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 50 | 1.3% | 43 | 0.0% | 0.0% | 0.1% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 50 | 0.8% | 42 | 0.0% | 0.0% | 0.1% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 50 | 2.9% | 41 | 0.0% | 0.0% | 0.1% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 3.3% | 15.8% | 7.3% | 3.0 | 1 | 34 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 0.0% | 2.6% | 15.5% | 9.7% | 3.0 | 1 | 33 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 3.8% | 16.0% | 7.3% | 3.0 | 1 | 34 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 0.0% | 1.1% | 15.5% | 7.5% | 3.0 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 3.8% | 15.9% | 7.4% | 3.0 | 1 | 33 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 0.0% | 4.2% | 15.9% | 7.3% | 3.0 | 1 | 33 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 9.8% | 15.8% | 7.7% | 3.0 | 1 | 35 (100.0%) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (40 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 40 | KitchenIngredients 61.3% | HardwareAutoService 62.2% | 7 / 21 / 35 | 2; 3; 5 | 95.2% | 94.8% | 5: Ellis 37.8% – Turner 39.4% |
| S2. Accepts every call, on the Cleaning course | 40 | ParcelEconomy 35.4% | EventSupplies 36.6% | 10 / 11 / 31 | 3; 4; 6 | 86.5% | 80.4% | 5: Turner 43.0% – Young 44.8% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 40 | KitchenIngredients 60.9% | AcademySupplies 61.6% | 10 / 20 / 35 | 2; 3; 5 | 97.1% | 94.5% | 5: Turner 32.7% – Young 36.2% |
| S4. Settled save (everyone met), accepts every call | 40 | AcademySupplies 57.2% | SawyerCarParkWashNorth 59.6% | 14 / 36 / 36 | 3; 3; 5 | 90.8% | 96.7% | 5: Quinn 37.1% – Turner 38.8% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 40 | AcademySupplies 62.6% | HardwareAutoService 62.8% | 2 / 18 / 35 | 2; 3; 5 | 97.1% | 94.2% | 5: Ellis 34.5% – Turner 36.9% |
| S6. Julie's way, every Maplewood call declined | 40 | HardwareAutoService 62.7% | KitchenIngredients 64.4% | 2 / 18 / 34 | 2; 3; 5 | 97.8% | 94.5% | 5: Ellis 33.1% – Jensen 37.1% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 37 | AcademySupplies 65.0% | KitchenIngredients 65.8% | 0 / 14 / 27 | 3; 3; 5 | 94.2% | 93.9% | 5: Young 38.5% – Jensen 42.5% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| KitchenIngredients | 1 | 61.3% | 63.4% | 65.1% |
| HardwareAutoService | 1 | 62.2% | 59.7% | 62.8% |
| SawyerCarParkWashSouth | 1 | 64.3% | 61.0% | 65.7% |
| SawyerForecourtLeaves | 1 | 64.3% | 60.0% | 68.3% |
| AcademySupplies | 1 | 64.5% | 57.2% | 62.6% |
| SawyerCarParkWashNorth | 1 | 64.5% | 59.6% | 67.5% |
| HarvestStripLeaves | 1 | 64.8% | 67.8% | 66.5% |
| HarvestServiceWash | 1 | 66.3% | 66.0% | 66.5% |
| HarvestAisleSweep | 1 | 66.4% | 68.2% | 67.0% |
| StorefrontWindows | 1 | 66.5% | 66.0% | 67.1% |
| HarvestLotCleanup | 1 | 66.7% | 67.8% | 68.0% |
| ParcelEconomy | 1 | 66.7% | 62.9% | 70.2% |
| YardCleanup | 1 | 66.8% | 60.1% | 68.8% |
| SawyerStaffLotCleanup | 1 | 67.3% | 61.3% | 67.7% |
| SawyerCarParkCleanup | 1 | 67.5% | 60.3% | 69.1% |
| HarvestCrossAisleSweep | 1 | 67.6% | 65.8% | 68.3% |
| ParcelPremier | 1 | 67.7% | 65.3% | 68.1% |
| EventSupplies | 1 | 68.4% | 64.7% | 66.3% |
| OfficeParcel | 1 | 68.9% | 65.2% | 67.5% |
| WarehouseSweep | 1 | 68.9% | 67.4% | 71.5% |
| JunctionForecourtLeaves | 1 | 69.8% | 68.1% | 71.1% |
| ProduceOrder | 1 | 71.0% | 62.5% | 73.0% |
| AcademyDocuments | 1 | 72.8% | 65.8% | 73.5% |
| JunctionOfficeWindows | 1 | 73.3% | 67.6% | 72.9% |
| CommunityNotices | 1 | 74.2% | 65.0% | 75.9% |
| ProduceStagingSweep | 1 | 75.5% | 69.3% | 79.3% |
| TownHallPorticoWash | 1 | 75.5% | 66.4% | 77.9% |
| TownHallSweep | 1 | 75.6% | 67.5% | 76.3% |
| TownHallForecourtLeaves | 1 | 76.2% | 68.2% | 77.3% |
| ProduceWindows | 1 | 77.0% | 68.6% | 78.3% |
| ProduceForecourtWash | 1 | 77.3% | 66.8% | 76.3% |
| TownHallLawn | 1 | 77.5% | 69.0% | 78.4% |
| FrontageLeaves | 1 | 77.8% | 66.7% | 78.0% |
| ProduceRackSweep | 1 | 78.2% | 67.3% | 77.3% |
| ProduceLotCleanup | 1 | 78.3% | 67.8% | 77.7% |
| ContractDetail | 1 | 95.0% | 96.5% | 93.2% |
| ForecourtWash | 1 | 95.8% | 97.4% | 95.5% |
| ExteriorDetail | 1 | 95.9% | 96.0% | 94.2% |
| DealerDetails | 5 | 97.8% | 98.3% | 95.8% |
| TownHallDocuments | 1 | 100.0% | 64.6% | 100.0% |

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
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 99.2% | 100.0% | – | – | 1.4% | – |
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
| R1 | Every built Westbridge job type rings (at least 20 times in each Level 11 1,000-call profile; a family is one job type) | ❌ fail | fewest: 6 (ParcelEconomy in P8); the fewest one job of a shared type: 1 (CollectionDetail in P9) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 68% (P3) to 72% (P10) |
| R3 | In 9 of 10 fifty-call sessions (S1, S4, S5): every built Westbridge job type rings, and the busiest gets at most twice the average | ❌ fail | S1: 0% and 3%; S4: 0% and 1%; S5: 0% and 4%; the lowest job type rings in 61% (S1), 57% (S4), 63% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 0.5%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 28% (P10); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 68%, P3 68%; Cleaning 48% of P8's calls (48% in P1); Landscaping 50% of P9's (15% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | -0.1 and -1.2 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 34 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Parker in P13, Westbridge), in 549 picks; over 1000-call sessions 2.76× (Foster in P2, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 5.20× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer calls, in 9 of 10 fifty-call sessions (S1, S5) | ❌ fail | S1 0%, S5 0%; every customer with a job of their own: S1 95%, S5 94% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ✅ pass | FC-A 100%, FC-E 100%, FC-F 100% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ✅ pass | FC-B 100%; FC-C 100%; FC-H 100%; FC-I 100%; after a second decline, as the third call again in 0% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ✅ pass | FC-E 100%, FC-F 100% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 1% of runs |
| W1 | Nothing pending is ever offered or rung (10 pending: SawyerStoreSweep, SpaBaySweep, SpaBirchLeaves, SpaWindows, TownHallWindows, TravelCenterCornerLeaves, TravelCenterLawn, TravelCenterShopSweep, TravelCenterWalkLeaves, TravelCenterWindows) | ✅ pass | 0 offers of one in 847250 picks; 0 calls of one rung |

## 6. A save like Julie's, every call declined (20000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 66% | 15.3% | 1.1–15.6% | 2.46× (Collins) | 2 |
| Gameplay's Studio save (the six others met, one job each) | 66% | 15.2% | 1.2–15.5% | 2.45× (Collins) | 2 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 16 | Alvarez 3.8%, 2.00× | Collins 3.8%, 2.00× | Priya 0.3%, 0.18× |
| Westbridge | 12 | Bennett 11.7%, 2.00× | Ortiz 11.7%, 2.00× | Young 0.6%, 0.10× |

