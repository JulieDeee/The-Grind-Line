# Call-selection simulation: rules at gameplay/level12-jobs

Source: gameplay/level12-jobs (HEAD 55c2418). Level 12. Version 6 window on: true. 1000 calls a profile; 200 sessions of 50 calls.

**A preview with --settled:** Config/Calls loaded with LEVEL_12_SETTLED on, and 8 pending jobs switched on for this run only (BrightwaterSweep, CarTrunkOrders, CopperSpoonSweep, LakesideSweep, StarLaundrySweep, TruckStopCleaning, WillowYardOne, WillowYardTwo). The files are unchanged.

## 1. What can ring at Level 12 (a settled save, everyone free)

Customer jobs in Config/NPCs: 173. CallService.offersFor gives 82 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **64**: 6 Maplewood, 58 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 58 in 64 = 91%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 71 |
| can ring | 82 |
| job above the player's level | 6 |
| outgrown: its bigger job CarTrunkOrders can ring | 1 |
| outgrown: its bigger job TruckStopCleaning can ring | 1 |
| retired at this level (the 60-jobs ladder) | 12 |

Maplewood jobs that can ring: CenterGardening, FencePainting, GroundsMowing, HomeCleaning, MixedRoute, PressureWashing.

**Westbridge, job by job:**

| Customer | Job | Level | Can ring? |
|---|---|---|---|
| Becker (Harvest Foods) | DryGoodsRun | 12 | yes |
| Becker (Harvest Foods) | HarvestAisleSweep | 11 | retired at this level (the 60-jobs ladder) |
| Becker (Harvest Foods) | HarvestApronWashNorth | 11 | yes |
| Becker (Harvest Foods) | HarvestApronWashSouth | 11 | yes |
| Becker (Harvest Foods) | HarvestCrossAisleSweep | 11 | yes |
| Becker (Harvest Foods) | HarvestLotCleanup | 11 | yes |
| Becker (Harvest Foods) | HarvestServiceWash | 11 | retired at this level (the 60-jobs ladder) |
| Becker (Harvest Foods) | HarvestStripLeaves | 11 | yes |
| Becker (Harvest Foods) | KitchenSupply | 13 | job above the player's level |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallPorticoWash | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | yes |
| Chen (Star Laundry) | CollectionRoute | 12 | yes |
| Chen (Star Laundry) | GarmentCollection | 13 | job above the player's level |
| Chen (Star Laundry) | StarLaundrySweep | 12 | yes |
| Chen (Star Laundry) | WillowYardOne | 12 | yes |
| Dawson (Westbridge Travel Center) | DieselLaneWashD1 | 11 | retired at this level (the 60-jobs ladder) |
| Dawson (Westbridge Travel Center) | DieselLaneWashD2 | 11 | retired at this level (the 60-jobs ladder) |
| Dawson (Westbridge Travel Center) | ForecourtWash | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterLawn | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterShopSweep | 11 | outgrown: its bigger job TruckStopCleaning can ring |
| Dawson (Westbridge Travel Center) | TravelCenterWindows | 11 | yes |
| Dawson (Westbridge Travel Center) | TruckParkingCleanupA | 11 | yes |
| Dawson (Westbridge Travel Center) | TruckParkingCleanupB | 11 | retired at this level (the 60-jobs ladder) |
| Dawson (Westbridge Travel Center) | TruckStopCleaning | 12 | yes |
| Delgado (Precision Auto Spa) | ContractDetail | 11 | yes |
| Delgado (Precision Auto Spa) | ExteriorDetail | 11 | yes |
| Delgado (Precision Auto Spa) | SpaPayLaneWash | 11 | retired at this level (the 60-jobs ladder) |
| Delgado (Precision Auto Spa) | SpaVacuumBayWash | 11 | yes |
| Delgado (Precision Auto Spa) | SpaWindows | 11 | yes |
| Ellis (Westbridge Auto Service) | ServiceDetail | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionApronWash | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionForecourtLeaves | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionOfficeWindows | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionRearLaneCleanup | 11 | retired at this level (the 60-jobs ladder) |
| Hayes (Junction Freight & Parcel) | JunctionTruckCourtCleanup | 11 | yes |
| Hayes (Junction Freight & Parcel) | MotorRowParcelRound | 11 | yes |
| Hayes (Junction Freight & Parcel) | ParcelRound | 13 | job above the player's level |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | yes |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Hayes (Junction Freight & Parcel) | WestParcelRound | 11 | yes |
| Jensen (Motor Row Collision & Recovery) | CollectionDetail | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | yes |
| Moretti (The Copper Spoon) | CopperSpoonSweep | 12 | yes |
| Moretti (The Copper Spoon) | EventServing | 12 | yes |
| Ortiz (Westbridge Produce) | CarTrunkOrders | 12 | yes |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | yes |
| Ortiz (Westbridge Produce) | ProduceApronWashNorth | 11 | retired at this level (the 60-jobs ladder) |
| Ortiz (Westbridge Produce) | ProduceApronWashSouth | 11 | retired at this level (the 60-jobs ladder) |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceLotCleanup | 11 | outgrown: its bigger job CarTrunkOrders can ring |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRound | 13 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceStagingSweep | 11 | retired at this level (the 60-jobs ladder) |
| Ortiz (Westbridge Produce) | ProduceWindows | 11 | yes |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | yes |
| Parker (Lakeside Event Rentals) | EventTearDown | 12 | yes |
| Parker (Lakeside Event Rentals) | LakesideSweep | 12 | yes |
| Quinn (Premier Automotive) | ShowroomDetail | 11 | yes |
| Sawyer (Sawyer Lumber) | HartwellRestock | 13 | job above the player's level |
| Sawyer (Sawyer Lumber) | SawyerApronWash | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkCleanup | 11 | retired at this level (the 60-jobs ladder) |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashNorth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashSouth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStaffLotCleanup | 11 | retired at this level (the 60-jobs ladder) |
| Sawyer (Sawyer Lumber) | SawyerStoreSweep | 11 | yes |
| Sawyer (Sawyer Lumber) | YardCleanup | 11 | yes |
| Turner (Westbridge Commercial Motors) | FleetDetail | 11 | yes |
| Vasquez (Brightwater Linen) | BrightwaterSweep | 12 | yes |
| Vasquez (Brightwater Linen) | LinenDelivery | 13 | job above the player's level |
| Vasquez (Brightwater Linen) | LinenRound | 12 | yes |
| Vasquez (Brightwater Linen) | WillowYardTwo | 12 | yes |
| Young (Economy Motors) | LotDetail | 11 | yes |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 58 | 6 |
| Bike, nothing fitted | 0 | 58 | 6 |
| Bike and basket | 2 | 58 | 6 |
| Bike, basket and panniers | 4 | 64 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 12: bike with basket and panniers, accepts every call | 70% (696 of 1000) | 64 (6 + 58) | 30 (16) | 0% | 4% | 2 | 1 | 5 | 19 |
| P2 | Settled: no bike (no cargo), accepts every call | 68% (681 of 1000) | 57 (5 + 52) | 29 (15) | 1% | 8% | 2 | 1 | 7 | 18 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 68% (683 of 1000) | 58 (5 + 53) | 30 (16) | 1% | 8% | 2 | 1 | 6 | 18 |
| P4 | Settled: bike with the basket only | 71% (709 of 1000) | 58 (5 + 53) | 30 (16) | 1% | 6% | 3 | 1 | 6 | 18 |
| P5 | Settled: standing in Westbridge at the start | 71% (714 of 1000) | 64 (6 + 58) | 30 (16) | 0% | 4% | 2 | 1 | 5 | 18 |
| P6 | Settled: declines every Maplewood call | 69% (690 of 1000) | 64 (6 + 58) | 30 (16) | 0% | 5% | 2 | 1 | 5 | 28 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 69% (691 of 1000) | 64 (6 + 58) | 30 (16) | 0% | 4% | 2 | 1 | 5 | 24 |
| P8 | Settled: on the Cleaning course | 72% (720 of 1000) | 64 (6 + 58) | 30 (16) | 1% | 6% | 3 | 1 | 5 | 18 |
| P9 | Settled: Preferred Work Landscaping | 73% (730 of 1000) | 64 (6 + 58) | 30 (16) | 1% | 4% | 2 | 1 | 4 | 17 |
| P10 | Just reached Level 12 (Westbridge's introductions start now), accepts every call | 68% (683 of 1000) | 64 (6 + 58) | 30 (16) | 0% | 6% | 2 | 1 | 5 | 18 |
| P11 | Just reached Level 12, declines every Maplewood call | 71% (714 of 1000) | 63 (6 + 57) | 29 (15) | 0% | 4% | 2 | 1 | 6 | 27 |
| P12 | Just reached Level 12, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 70% (705 of 1000) | 64 (6 + 58) | 30 (16) | 0% | 4% | 2 | 1 | 5 | 27 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 71% (714 of 1000) | 64 (6 + 58) | 30 (16) | 1% | 5% | 2 | 1 | 4 | 18 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Sawyer 8% | Ortiz 8% | 16% | 3 | 1 |
| P2 | Ortiz 9% | Becker 8% | 17% | 3 | 1 |
| P3 | Becker 8% | Dawson 8% | 16% | 3 | 1 |
| P4 | Sawyer 9% | Ortiz 9% | 18% | 3 | 1 |
| P5 | Becker 9% | Ortiz 8% | 18% | 3 | 1 |
| P6 | Becker 9% | Hayes 9% | 18% | 3 | 1 |
| P7 | Becker 8% | Ortiz 8% | 16% | 3 | 1 |
| P8 | Becker 9% | Ortiz 8% | 17% | 3 | 1 |
| P9 | Bennett 10% | Collins 9% | 19% | 3 | 1 |
| P10 | Becker 9% | Hayes 8% | 18% | 3 | 1 |
| P11 | Becker 8% | Hayes 8% | 17% | 3 | 1 |
| P12 | Becker 9% | Hayes 9% | 18% | 3 | 1 |
| P13 | Hayes 9% | Becker 9% | 18% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | BrightwaterSweep | CarTrunkOrders | CateringDrop | CollectionDetail | CollectionRoute | ContractDetail | CopperSpoonSweep | DryGoodsRun | EventServing | EventSetup | EventTearDown | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | HarvestApronWashNorth | HarvestApronWashSouth | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestStripLeaves | JunctionApronWash | JunctionForecourtLeaves | JunctionOfficeWindows | JunctionTruckCourtCleanup | LakesideSweep | LinenRound | LotDetail | MarketRestock | MotorRowParcelRound | ProduceForecourtWash | ProduceRackSweep | ProduceWindows | SawyerApronWash | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStoreSweep | ServiceDetail | ShopParcels | ShowroomDetail | SpaVacuumBayWash | SpaWindows | StarLaundrySweep | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | TravelCenterLawn | TravelCenterWindows | TruckParkingCleanupA | TruckStopCleaning | WarehouseSweep | WestParcelRound | WillowYardOne | WillowYardTwo | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 15 | 12 | 15 | 3 | 15 | 16 | 14 | 10 | 15 | 15 | 15 | 15 | 5 | 15 | 13 | 10 | 10 | 10 | 9 | 9 | 9 | 8 | 9 | 8 | 15 | 15 | 2 | 13 | 8 | 14 | 12 | 13 | 14 | 14 | 15 | 13 | 14 | 4 | 9 | 2 | 15 | 15 | 15 | 8 | 14 | 15 | 14 | 16 | 15 | 14 | 15 | 14 | 14 | 8 | 9 | 15 | 15 | 13 |
| P2 | 14 | 15 | 15 | 5 | 0 | 13 | 13 | 12 | 15 | 14 | 16 | 15 | 3 | 14 | 15 | 12 | 11 | 13 | 12 | 11 | 13 | 13 | 12 | 13 | 13 | 0 | 6 | 15 | 0 | 15 | 14 | 15 | 14 | 14 | 14 | 13 | 12 | 0 | 13 | 4 | 15 | 14 | 15 | 12 | 0 | 15 | 14 | 15 | 15 | 16 | 14 | 15 | 14 | 13 | 0 | 15 | 14 | 14 |
| P3 | 16 | 12 | 15 | 3 | 0 | 15 | 16 | 12 | 17 | 16 | 15 | 16 | 3 | 16 | 11 | 12 | 12 | 11 | 12 | 12 | 13 | 13 | 13 | 14 | 15 | 0 | 3 | 13 | 0 | 12 | 12 | 12 | 14 | 11 | 11 | 12 | 12 | 4 | 13 | 5 | 15 | 16 | 16 | 12 | 0 | 16 | 15 | 14 | 15 | 16 | 16 | 16 | 15 | 13 | 0 | 16 | 16 | 12 |
| P4 | 15 | 14 | 16 | 1 | 0 | 16 | 16 | 9 | 15 | 15 | 16 | 15 | 5 | 15 | 15 | 11 | 11 | 10 | 11 | 11 | 12 | 12 | 13 | 13 | 16 | 0 | 4 | 14 | 0 | 15 | 15 | 14 | 15 | 15 | 15 | 16 | 15 | 4 | 14 | 4 | 16 | 16 | 16 | 10 | 0 | 16 | 17 | 16 | 16 | 16 | 16 | 14 | 16 | 13 | 0 | 15 | 17 | 16 |
| P5 | 13 | 14 | 15 | 6 | 14 | 15 | 14 | 13 | 14 | 14 | 14 | 14 | 2 | 14 | 13 | 14 | 13 | 13 | 14 | 13 | 10 | 11 | 9 | 9 | 14 | 14 | 5 | 13 | 10 | 14 | 14 | 14 | 13 | 13 | 12 | 14 | 13 | 1 | 10 | 3 | 13 | 14 | 14 | 13 | 15 | 16 | 14 | 14 | 14 | 13 | 13 | 14 | 14 | 10 | 9 | 14 | 15 | 13 |
| P6 | 12 | 12 | 13 | 4 | 14 | 14 | 13 | 13 | 14 | 14 | 13 | 13 | 3 | 13 | 12 | 13 | 13 | 13 | 13 | 13 | 11 | 10 | 11 | 12 | 14 | 14 | 3 | 13 | 11 | 12 | 12 | 13 | 11 | 12 | 13 | 13 | 12 | 4 | 10 | 2 | 13 | 14 | 14 | 13 | 13 | 13 | 13 | 14 | 13 | 13 | 15 | 13 | 13 | 10 | 11 | 15 | 13 | 12 |
| P7 | 13 | 14 | 15 | 2 | 13 | 14 | 14 | 11 | 15 | 16 | 14 | 14 | 5 | 14 | 13 | 12 | 13 | 11 | 11 | 13 | 9 | 9 | 9 | 8 | 14 | 14 | 2 | 14 | 9 | 14 | 14 | 13 | 12 | 12 | 12 | 12 | 13 | 3 | 9 | 3 | 13 | 15 | 14 | 12 | 13 | 14 | 14 | 15 | 15 | 13 | 14 | 14 | 14 | 9 | 9 | 14 | 15 | 12 |
| P8 | 13 | 15 | 17 | 9 | 17 | 19 | 12 | 14 | 19 | 18 | 17 | 19 | 3 | 13 | 17 | 11 | 12 | 11 | 12 | 17 | 11 | 10 | 10 | 11 | 12 | 13 | 3 | 14 | 7 | 13 | 12 | 12 | 11 | 12 | 10 | 20 | 11 | 3 | 7 | 3 | 12 | 12 | 13 | 13 | 12 | 14 | 13 | 12 | 12 | 19 | 12 | 12 | 12 | 10 | 7 | 18 | 15 | 12 |
| P9 | 9 | 8 | 9 | 4 | 8 | 9 | 9 | 9 | 9 | 9 | 8 | 9 | 3 | 9 | 38 | 7 | 7 | 8 | 7 | 37 | 6 | 38 | 7 | 6 | 10 | 9 | 1 | 7 | 6 | 8 | 6 | 7 | 9 | 9 | 8 | 38 | 7 | 2 | 7 | 1 | 38 | 8 | 8 | 8 | 8 | 37 | 37 | 9 | 8 | 39 | 8 | 9 | 9 | 7 | 5 | 38 | 37 | 9 |
| P10 | 16 | 12 | 14 | 4 | 14 | 14 | 13 | 14 | 15 | 13 | 15 | 13 | 3 | 13 | 13 | 13 | 12 | 13 | 14 | 13 | 10 | 11 | 10 | 11 | 14 | 13 | 4 | 12 | 10 | 11 | 12 | 12 | 10 | 10 | 10 | 11 | 9 | 2 | 10 | 3 | 12 | 15 | 14 | 13 | 13 | 14 | 16 | 15 | 14 | 11 | 13 | 13 | 13 | 11 | 11 | 14 | 15 | 10 |
| P11 | 14 | 13 | 15 | 0 | 16 | 14 | 14 | 13 | 15 | 14 | 14 | 15 | 5 | 14 | 14 | 12 | 12 | 12 | 12 | 13 | 10 | 10 | 12 | 10 | 16 | 13 | 4 | 15 | 10 | 14 | 13 | 15 | 13 | 14 | 13 | 13 | 13 | 2 | 10 | 4 | 14 | 14 | 15 | 11 | 13 | 13 | 12 | 13 | 13 | 14 | 14 | 14 | 14 | 11 | 11 | 15 | 14 | 14 |
| P12 | 13 | 14 | 14 | 2 | 13 | 13 | 15 | 14 | 13 | 13 | 13 | 13 | 3 | 14 | 15 | 14 | 13 | 13 | 13 | 13 | 12 | 11 | 11 | 12 | 13 | 13 | 4 | 13 | 10 | 14 | 14 | 13 | 12 | 14 | 14 | 14 | 13 | 3 | 11 | 3 | 13 | 13 | 12 | 12 | 14 | 14 | 13 | 14 | 13 | 13 | 14 | 13 | 14 | 12 | 11 | 13 | 13 | 12 |
| P13 | 13 | 13 | 14 | 5 | 15 | 13 | 15 | 13 | 14 | 13 | 14 | 14 | 2 | 13 | 14 | 12 | 13 | 12 | 12 | 13 | 11 | 12 | 11 | 11 | 14 | 15 | 4 | 14 | 12 | 13 | 13 | 13 | 12 | 12 | 13 | 13 | 13 | 3 | 11 | 2 | 14 | 14 | 14 | 12 | 14 | 15 | 14 | 14 | 14 | 13 | 13 | 15 | 14 | 11 | 12 | 14 | 14 | 14 |

**P1, calls by job:** PressureWashing 62, FencePainting 61, HomeCleaning 61, GroundsMowing 42, MixedRoute 41, CenterGardening 37, ContractDetail 16, TownHallPorticoWash 16, BrightwaterSweep 15, CateringDrop 15, CollectionRoute 15, EventServing 15, EventSetup 15, EventTearDown 15, ExteriorDetail 15, ForecourtWash 15, LakesideSweep 15, LinenRound 15, SawyerCarParkWashSouth 15, SpaVacuumBayWash 15, SpaWindows 15, StarLaundrySweep 15, TownHallForecourtLeaves 15, TownHallSweep 15, TravelCenterWindows 15, WillowYardOne 15, WillowYardTwo 15, CopperSpoonSweep 14, ProduceForecourtWash 14, SawyerApronWash 14, SawyerCarParkWashNorth 14, SawyerStoreSweep 14, TownHallDocuments 14, TownHallLawn 14, TravelCenterLawn 14, TruckParkingCleanupA 14, TruckStopCleaning 14, FrontageLeaves 13, MarketRestock 13, ProduceWindows 13, SawyerForecourtLeaves 13, YardCleanup 13, CarTrunkOrders 12, ProduceRackSweep 12, DryGoodsRun 10, HarvestApronWashNorth 10, HarvestApronWashSouth 10, HarvestCrossAisleSweep 10, HarvestLotCleanup 9, HarvestStripLeaves 9, JunctionApronWash 9, JunctionOfficeWindows 9, ShopParcels 9, WestParcelRound 9, JunctionForecourtLeaves 8, JunctionTruckCourtCleanup 8, MotorRowParcelRound 8, StorefrontWindows 8, WarehouseSweep 8, FleetDetail 5, ServiceDetail 4, CollectionDetail 3, LotDetail 2, ShowroomDetail 2.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 70% | 3235 |
| P2 | 1000 | 68% | 3261 |
| P3 | 1000 | 68% | 3254 |
| P4 | 1000 | 71% | 3287 |
| P5 | 1000 | 71% | 3302 |
| P6 | 690 | 100% | 2127 |
| P7 | 722 | 69% | 2527 |
| P8 | 1000 | 72% | 3264 |
| P9 | 1000 | 73% | 3471 |
| P10 | 1000 | 68% | 3269 |
| P11 | 714 | 100% | 2183 |
| P12 | 725 | 97% | 2250 |
| P13 | 1000 | 71% | 3278 |

**P10, Westbridge introductions:** Chen at 0 min, Parker at 3 min, Vasquez at 14 min, Moretti at 23 min.

**P11, Westbridge introductions:** Chen at 1 min, Parker at 4 min, Vasquez at 13 min, Moretti at 24 min.

**P12, Westbridge introductions:** Chen at 0 min, Parker at 3 min, Vasquez at 20 min, Moretti at 23 min.

## 3. 200 sessions of 50 calls, like Julie's

An existing player who has just reached Level 12: every Maplewood customer and every Level 11 Westbridge customer known, their jobs done, Level 12's introductions starting now; the bike with basket and panniers. (Below, "Julie's session" is her Level 11 report.)

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 35.0 (31–39) | 31.7 | 3.3 | 4.0% | 159 |
| S2. Accepts every call, on the Cleaning course | 34.6 (31–39) | 31.2 | 3.4 | 3.5% | 159 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 35.0 (31–39) | 31.5 | 3.6 | 3.5% | 119 |
| S4. Settled save (everyone met), accepts every call | 34.9 (30–39) | 31.2 | 3.7 | 5.5% | 158 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 34.9 (31–38) | 31.6 | 3.3 | 6.0% | 112 |
| S6. Julie's way, every Maplewood call declined | 35.1 (31–39) | 31.8 | 3.2 | 7.5% | 106 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 34.7 (31–39) | 31.2 | 3.4 | 7.0% | 111 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 2.5% | 0 | 1.5% | 0 | 0.0% | 0.0% | 0.0% |
| S2. Accepts every call, on the Cleaning course | 2.0% | 0 | 2.0% | 0 | 0.0% | 0.0% | 0.0% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 2.0% | 0 | 4.5% | 0 | 0.5% | 0.0% | 0.0% |
| S4. Settled save (everyone met), accepts every call | 1.5% | 50 | 1.5% | 50 | 0.0% | 0.0% | 0.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 1.0% | 0 | 5.0% | 0 | 0.5% | 0.0% | 0.0% |
| S6. Julie's way, every Maplewood call declined | 1.0% | 0 | 2.5% | 0 | 0.0% | 0.0% | 0.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 6.0% | 0 | 7.5% | 0 | 0.0% | 0.0% | 0.0% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 0.5% | 10.9% | 7.9% | 2.7 | 1 | 22 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 0.0% | 0.5% | 10.7% | 8.6% | 2.6 | 1 | 23 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 1.0% | 11.0% | 8.0% | 2.7 | 1 | 22 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 0.0% | 0.0% | 11.3% | 7.9% | 2.8 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 0.5% | 10.8% | 8.0% | 2.6 | 0 | 22 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 0.0% | 1.0% | 10.8% | 7.8% | 2.6 | 0 | 22 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 1.0% | 11.1% | 8.1% | 2.7 | 0 | 21 (100.0%) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (54 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 54 | WestParcelRound 36.0% | HarvestApronWashSouth 37.5% | 37 / 40 / 52 | 2; 3; 4 | 99.5% | 87.5% | 5: Ellis 29.0% – Turner 33.5% |
| S2. Accepts every call, on the Cleaning course | 54 | MotorRowParcelRound 36.5% | WestParcelRound 36.5% | 39 / 45 / 53 | 2; 3; 4 | 98.5% | 79.5% | 5: Ellis 29.5% – Jensen 39.0% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 54 | WarehouseSweep 40.0% | WestParcelRound 40.0% | 36 / 40 / 52 | 2; 3; 3 | 100.0% | 83.5% | 5: Young 27.0% – Turner 36.0% |
| S4. Settled save (everyone met), accepts every call | 54 | JunctionApronWash 36.0% | DryGoodsRun 43.0% | 50 / 52 / 53 | 2; 3; 4 | 99.0% | 77.0% | 5: Ellis 33.5% – Young 37.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 54 | WarehouseSweep 36.0% | JunctionApronWash 38.5% | 36 / 39 / 51 | 2; 3; 3 | 100.0% | 87.0% | 5: Ellis 26.5% – Turner 37.0% |
| S6. Julie's way, every Maplewood call declined | 54 | JunctionApronWash 34.0% | HarvestApronWashNorth 41.0% | 36 / 40 / 53 | 2; 3; 4 | 99.5% | 86.5% | 5: Ellis 24.5% – Quinn 39.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 51 | JunctionTruckCourtCleanup 38.0% | HarvestCrossAisleSweep 42.5% | 33 / 36 / 44 | 2; 3; 4 | 99.0% | 77.5% | 5: Turner 31.5% – Jensen 38.5% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| WestParcelRound | 1 | 36.0% | 45.5% | 47.0% |
| HarvestApronWashSouth | 1 | 37.5% | 49.5% | 43.5% |
| MotorRowParcelRound | 1 | 40.5% | 46.5% | 42.5% |
| HarvestApronWashNorth | 1 | 41.0% | 48.0% | 39.0% |
| SawyerStoreSweep | 1 | 43.0% | 53.0% | 52.5% |
| WarehouseSweep | 1 | 43.0% | 43.5% | 36.0% |
| ProduceWindows | 1 | 44.0% | 55.5% | 45.5% |
| JunctionTruckCourtCleanup | 1 | 44.5% | 45.5% | 41.5% |
| SawyerCarParkWashNorth | 1 | 45.0% | 51.5% | 49.0% |
| StorefrontWindows | 1 | 45.0% | 52.5% | 52.0% |
| TownHallPorticoWash | 1 | 45.0% | 59.5% | 39.5% |
| TownHallSweep | 1 | 47.0% | 56.0% | 53.0% |
| HarvestCrossAisleSweep | 1 | 47.5% | 56.0% | 49.0% |
| JunctionForecourtLeaves | 1 | 47.5% | 45.5% | 41.5% |
| ProduceForecourtWash | 1 | 47.5% | 52.0% | 43.5% |
| HarvestStripLeaves | 1 | 48.0% | 51.0% | 48.5% |
| JunctionApronWash | 1 | 48.0% | 36.0% | 38.5% |
| SawyerForecourtLeaves | 1 | 48.5% | 54.5% | 50.5% |
| TownHallDocuments | 1 | 48.5% | 60.0% | 48.0% |
| YardCleanup | 1 | 48.5% | 53.5% | 54.5% |
| HarvestLotCleanup | 1 | 49.0% | 49.0% | 49.0% |
| JunctionOfficeWindows | 1 | 49.5% | 45.5% | 42.0% |
| TownHallLawn | 1 | 50.5% | 58.0% | 56.5% |
| TruckParkingCleanupA | 1 | 51.0% | 53.0% | 53.5% |
| SawyerApronWash | 1 | 52.0% | 60.5% | 51.5% |
| ProduceRackSweep | 1 | 53.0% | 57.5% | 44.5% |
| ForecourtWash | 1 | 53.5% | 59.5% | 48.0% |
| SpaVacuumBayWash | 1 | 53.5% | 55.5% | 55.0% |
| FrontageLeaves | 1 | 54.5% | 58.0% | 42.5% |
| SawyerCarParkWashSouth | 1 | 54.5% | 54.5% | 46.5% |
| TravelCenterWindows | 1 | 55.5% | 63.0% | 54.0% |
| TravelCenterLawn | 1 | 57.0% | 60.5% | 54.5% |
| TownHallForecourtLeaves | 1 | 57.5% | 55.5% | 58.0% |
| ContractDetail | 1 | 58.0% | 64.0% | 52.0% |
| ExteriorDetail | 1 | 61.5% | 66.5% | 55.0% |
| SpaWindows | 1 | 62.5% | 64.0% | 57.5% |
| CopperSpoonSweep | 1 | 64.0% | 60.5% | 75.0% |
| ShopParcels | 1 | 65.0% | 43.5% | 65.0% |
| DryGoodsRun | 1 | 66.0% | 43.0% | 71.5% |
| MarketRestock | 1 | 69.5% | 57.5% | 70.5% |
| EventServing | 1 | 70.0% | 60.5% | 70.5% |
| BrightwaterSweep | 1 | 70.5% | 52.5% | 69.5% |
| CarTrunkOrders | 1 | 70.5% | 60.0% | 74.5% |
| TruckStopCleaning | 1 | 72.5% | 59.0% | 81.0% |
| LinenRound | 1 | 74.5% | 61.5% | 74.5% |
| CateringDrop | 1 | 75.0% | 59.5% | 68.5% |
| CollectionRoute | 1 | 76.0% | 63.0% | 80.5% |
| LakesideSweep | 1 | 77.0% | 63.5% | 74.0% |
| WillowYardOne | 1 | 77.0% | 62.0% | 79.0% |
| StarLaundrySweep | 1 | 77.5% | 66.5% | 76.0% |
| EventTearDown | 1 | 78.0% | 63.5% | 79.0% |
| EventSetup | 1 | 79.5% | 59.5% | 73.5% |
| WillowYardTwo | 1 | 80.5% | 70.5% | 75.5% |
| DealerDetails | 5 | 98.0% | 99.0% | 97.5% |

## 4. The first Level 11 call: Mrs. Bennett's documents run (50 runs of 30 calls each)

Julie approved (L2): the first Level 11 call is Mrs. Bennett's documents run (TownHallDocuments), for every Level 11 player who hasn't done it, her own save included. Her introduction comes first. If the run is declined or missed, it comes back once after two other calls; after a second decline it joins the rotation at twice the chance. A save that has done it is left alone.

| # | Run | Mrs. Bennett known by the end | She called (in the run's calls) | Her introduction before her first call | The first call after her introduction is the documents run | Seconds from her introduction to it (mean, max) | The run's very first call is the documents run | Introduced at (minutes, mean) |
|---|---|---|---|---|---|---|---|---|
| FC-A | Just reached Level 11, accepts every call | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.7 |
| FC-B | Just reached Level 11, declines the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.7 |
| FC-C | Just reached Level 11, misses the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.7 |
| FC-D | Just reached Level 11, declines the documents run twice | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.7 |
| FC-E | A save like Julie's (everyone met but Mrs. Bennett, never introduced), from the moment she joins, accepts every call | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |
| FC-F | A save like Julie's, from the moment she joins, answered her way | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 98.0% | 100.0% | – | – | 2.0% | – |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | 100.0% | 100.0% | 100.0% | 100.0% | 10 (at most 10) | 100.0% | 0.2 |

**Declined or missed:** when the documents run comes back.

| # | Run | Runs where it was declined or missed the first time | It rang again as the third call after (two other calls between) | It rang again within 3 calls | Declined twice | After the second decline, it rang again as the third call after |
|---|---|---|---|---|---|---|
| FC-B | Just reached Level 11, declines the documents run the first time | 50 | 100.0% | 100.0% | 0 | – |
| FC-C | Just reached Level 11, misses the documents run the first time | 50 | 100.0% | 100.0% | 0 | – |
| FC-D | Just reached Level 11, declines the documents run twice | 50 | 100.0% | 100.0% | 50 | 0.0% |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | 50 | 100.0% | 100.0% | 0 | – |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | 50 | 100.0% | 100.0% | 0 | – |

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

**16 of 18 pass.**

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job type rings (at least 10 times in each Level 12 1,000-call profile but P8, P9; a family is one job type) | ❌ fail | fewest: 8 (WarehouseSweep in P1); in P8, P9: 5 (WestParcelRound in P9); the fewest one job of a shared type: 0 (ServiceDetail in P2) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 68% (P2) to 71% (P5) |
| R3 | Each built Westbridge job type rings in at least 1 in 3 of fifty-call sessions (Julie lowered it from 60%, 2026-12-24), and none gets more than 4 calls in 9 of 10 (S1, S4, S5) | ✅ pass | S1: lowest 36.0%, most of one type 3 (90th percentile); S4: lowest 36.0%, most of one type 3 (90th percentile); S5: lowest 36.0%, most of one type 3 (90th percentile); every job type together: 0% (S1), 0% (S4), 0% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 1.2%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 29% (P5); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 68%, P3 68%; Cleaning 48% of P8's calls (49% in P1); Landscaping 50% of P9's (21% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | +0.3 and +0.2 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 12 (S1): every Level 12 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 22 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Collins in P6, Maplewood), in 550 picks; over 1000-call sessions 2.55× (Collins in P4, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 4.56× (Collins in P9, Maplewood) |
| R12 | Every Level 12 Westbridge customer with a job of their own calls in 9 of 10 fifty-call sessions, each on their own, and each customer sharing a job type in at least 1 of 3 (S1, S5) | ❌ fail | own job, lowest: S1 Moretti 96.5%, S5 Delgado 95.0% (under 9 in 10: S1 none; S5 none); the four lowest: S1 Moretti 96.5%, Bennett 97.5%, Chen 97.5%, Delgado 98.5%; S5 Delgado 95.0%, Moretti 98.5%, Parker 98.5%, Sawyer 98.5%; shared type, lowest: S1 Ellis 29.0%, S5 Ellis 26.5%; for information, sessions in which every own-job customer called (the reading before 2026-12-24): S1 87.5%, S5 87.0% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ✅ pass | FC-A 100%, FC-E 100%, FC-F 100% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ✅ pass | FC-B 100%; FC-C 100%; FC-H 100%; FC-I 100%; after a second decline, as the third call again in 0% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ✅ pass | FC-E 100%, FC-F 100% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 2% of runs |

## 6. A save like Julie's, every call declined (20000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 82% | 11.0% | 0.2–11.2% | 2.10× (Collins) | 0 |
| Gameplay's Studio save (the six others met, one job each) | 83% | 11.0% | 0.2–11.1% | 2.06× (Collins) | 1 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 14 | Collins 4.3%, 2.00× | Grant 4.3%, 2.00× | Rivera 0.5%, 0.25× |
| Westbridge | 16 | Hayes 8.7%, 2.00× | Becker 8.6%, 1.96× | Young 1.2%, 0.28× |

