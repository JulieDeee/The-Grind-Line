# Call-selection simulation: rules at b3e1283

Source: b3e1283 (HEAD b3e1283). Level 13. Version 6 window on: true. 1000 calls a profile; 200 sessions of 50 calls.

## 1. What can ring at Level 13 (a settled save, everyone free)

Customer jobs in Config/NPCs: 173. CallService.offersFor gives 82 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **68**: 4 Maplewood, 64 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 64 in 68 = 94%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 77 |
| can ring | 82 |
| outgrown: its bigger job CarTrunkOrders can ring | 1 |
| outgrown: its bigger job TruckStopCleaning can ring | 1 |
| retired at this level (the 60-jobs ladder) | 12 |

Maplewood jobs that can ring: CenterGardening, HomeCleaning, MixedRoute, PressureWashing.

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
| Becker (Harvest Foods) | KitchenSupply | 13 | yes |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallPorticoWash | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | yes |
| Chen (Star Laundry) | CollectionRoute | 12 | yes |
| Chen (Star Laundry) | GarmentCollection | 13 | yes |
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
| Hayes (Junction Freight & Parcel) | ParcelRound | 13 | yes |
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
| Ortiz (Westbridge Produce) | ProduceRound | 13 | yes |
| Ortiz (Westbridge Produce) | ProduceStagingSweep | 11 | retired at this level (the 60-jobs ladder) |
| Ortiz (Westbridge Produce) | ProduceWindows | 11 | yes |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | yes |
| Parker (Lakeside Event Rentals) | EventTearDown | 12 | yes |
| Parker (Lakeside Event Rentals) | LakesideSweep | 12 | yes |
| Quinn (Premier Automotive) | ShowroomDetail | 11 | yes |
| Sawyer (Sawyer Lumber) | HartwellRestock | 13 | yes |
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
| Vasquez (Brightwater Linen) | LinenDelivery | 13 | yes |
| Vasquez (Brightwater Linen) | LinenRound | 12 | yes |
| Vasquez (Brightwater Linen) | WillowYardTwo | 12 | yes |
| Young (Economy Motors) | LotDetail | 11 | yes |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 60 | 8 |
| Bike, nothing fitted | 0 | 60 | 8 |
| Bike and basket | 2 | 60 | 8 |
| Bike, basket and panniers | 4 | 68 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 13: bike with basket and panniers, accepts every call | 96% (964 of 1000) | 68 (4 + 64) | 30 (16) | 0% | 0% | 1 | 1 | 1 | 23 |
| P2 | Settled: no bike (no cargo), accepts every call | 97% (970 of 1000) | 59 (3 + 56) | 26 (15) | 0% | 0% | 1 | 1 | 1 | 23 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 97% (972 of 1000) | 60 (3 + 57) | 27 (16) | 0% | 1% | 1 | 1 | 1 | 23 |
| P4 | Settled: bike with the basket only | 97% (971 of 1000) | 60 (3 + 57) | 29 (16) | 0% | 1% | 2 | 1 | 2 | 23 |
| P5 | Settled: standing in Westbridge at the start | 96% (963 of 1000) | 68 (4 + 64) | 27 (16) | 0% | 1% | 1 | 1 | 1 | 23 |
| P6 | Settled: declines every Maplewood call | 95% (953 of 1000) | 68 (4 + 64) | 27 (16) | 0% | 1% | 1 | 1 | 2 | 24 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 97% (966 of 1000) | 68 (4 + 64) | 28 (16) | 0% | 0% | 1 | 1 | 1 | 29 |
| P8 | Settled: on the Cleaning course | 94% (937 of 1000) | 68 (4 + 64) | 26 (16) | 0% | 0% | 1 | 1 | 3 | 22 |
| P9 | Settled: Preferred Work Landscaping | 93% (931 of 1000) | 68 (4 + 64) | 27 (16) | 0% | 0% | 1 | 1 | 2 | 23 |
| P10 | Just reached Level 13 (Westbridge's introductions start now), accepts every call | 96% (965 of 1000) | 68 (4 + 64) | 28 (16) | 0% | 1% | 1 | 1 | 2 | 23 |
| P11 | Just reached Level 13, declines every Maplewood call | 96% (958 of 1000) | 68 (4 + 64) | 28 (16) | 0% | 0% | 1 | 1 | 2 | 24 |
| P12 | Just reached Level 13, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 97% (971 of 1000) | 68 (4 + 64) | 28 (16) | 0% | 0% | 1 | 1 | 1 | 24 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 71% (707 of 1000) | 63 (6 + 57) | 29 (15) | 0% | 4% | 2 | 1 | 4 | 20 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Hayes 12% | Sawyer 11% | 23% | 3 | 1 |
| P2 | Sawyer 12% | Becker 12% | 25% | 3 | 1 |
| P3 | Ortiz 12% | Sawyer 11% | 23% | 3 | 1 |
| P4 | Becker 12% | Sawyer 11% | 24% | 3 | 1 |
| P5 | Becker 12% | Ortiz 11% | 23% | 3 | 1 |
| P6 | Hayes 11% | Ortiz 11% | 22% | 3 | 1 |
| P7 | Becker 12% | Sawyer 11% | 24% | 3 | 1 |
| P8 | Sawyer 12% | Becker 11% | 23% | 3 | 1 |
| P9 | Bennett 12% | Sawyer 11% | 23% | 3 | 1 |
| P10 | Sawyer 12% | Ortiz 12% | 23% | 3 | 1 |
| P11 | Ortiz 12% | Becker 11% | 23% | 3 | 1 |
| P12 | Becker 12% | Sawyer 12% | 24% | 3 | 1 |
| P13 | Hayes 9% | Becker 9% | 17% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | BrightwaterSweep | CarTrunkOrders | CateringDrop | CollectionDetail | CollectionRoute | ContractDetail | CopperSpoonSweep | DryGoodsRun | EventServing | EventSetup | EventTearDown | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | GarmentCollection | HartwellRestock | HarvestApronWashNorth | HarvestApronWashSouth | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestStripLeaves | JunctionApronWash | JunctionForecourtLeaves | JunctionOfficeWindows | JunctionTruckCourtCleanup | KitchenSupply | LakesideSweep | LinenDelivery | LinenRound | LotDetail | MarketRestock | MotorRowParcelRound | ParcelRound | ProduceForecourtWash | ProduceRackSweep | ProduceRound | ProduceWindows | SawyerApronWash | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStoreSweep | ServiceDetail | ShopParcels | ShowroomDetail | SpaVacuumBayWash | SpaWindows | StarLaundrySweep | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | TravelCenterLawn | TravelCenterWindows | TruckParkingCleanupA | TruckStopCleaning | WarehouseSweep | WestParcelRound | WillowYardOne | WillowYardTwo | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 18 | 15 | 19 | 7 | 18 | 19 | 19 | 13 | 18 | 19 | 18 | 18 | 6 | 19 | 15 | 18 | 15 | 13 | 13 | 12 | 13 | 13 | 12 | 13 | 14 | 13 | 13 | 20 | 18 | 18 | 2 | 14 | 14 | 12 | 14 | 15 | 15 | 16 | 17 | 15 | 16 | 16 | 16 | 2 | 13 | 3 | 17 | 18 | 19 | 12 | 18 | 18 | 18 | 18 | 17 | 18 | 19 | 17 | 17 | 13 | 13 | 19 | 19 | 15 |
| P2 | 19 | 19 | 19 | 7 | 0 | 19 | 18 | 15 | 19 | 19 | 19 | 18 | 4 | 19 | 19 | 19 | 18 | 15 | 15 | 16 | 16 | 15 | 19 | 18 | 18 | 19 | 15 | 19 | 19 | 0 | 0 | 19 | 0 | 0 | 18 | 19 | 0 | 19 | 18 | 17 | 18 | 19 | 18 | 8 | 19 | 2 | 17 | 20 | 19 | 15 | 0 | 18 | 20 | 21 | 19 | 19 | 19 | 19 | 20 | 19 | 0 | 21 | 19 | 17 |
| P3 | 21 | 19 | 20 | 4 | 0 | 21 | 22 | 13 | 20 | 21 | 21 | 22 | 7 | 20 | 20 | 20 | 15 | 13 | 14 | 13 | 13 | 13 | 17 | 17 | 17 | 18 | 13 | 21 | 20 | 0 | 6 | 18 | 0 | 0 | 21 | 20 | 0 | 19 | 15 | 15 | 16 | 15 | 17 | 5 | 17 | 1 | 21 | 20 | 20 | 13 | 0 | 21 | 21 | 21 | 20 | 21 | 19 | 20 | 21 | 17 | 0 | 21 | 20 | 16 |
| P4 | 20 | 18 | 20 | 7 | 0 | 20 | 21 | 15 | 20 | 19 | 20 | 20 | 3 | 19 | 17 | 19 | 15 | 16 | 16 | 16 | 15 | 15 | 16 | 18 | 17 | 16 | 16 | 20 | 21 | 0 | 3 | 18 | 0 | 0 | 18 | 18 | 0 | 17 | 16 | 16 | 17 | 17 | 16 | 6 | 18 | 4 | 20 | 20 | 21 | 15 | 0 | 21 | 20 | 21 | 20 | 20 | 20 | 20 | 19 | 17 | 0 | 20 | 21 | 17 |
| P5 | 17 | 16 | 19 | 3 | 18 | 18 | 19 | 15 | 17 | 18 | 18 | 18 | 4 | 18 | 16 | 18 | 16 | 15 | 15 | 15 | 14 | 14 | 12 | 11 | 12 | 12 | 15 | 19 | 18 | 18 | 3 | 16 | 12 | 11 | 15 | 16 | 15 | 16 | 15 | 15 | 15 | 15 | 14 | 2 | 12 | 7 | 19 | 18 | 19 | 14 | 18 | 19 | 18 | 17 | 18 | 17 | 18 | 20 | 17 | 11 | 11 | 18 | 18 | 16 |
| P6 | 18 | 18 | 18 | 5 | 18 | 18 | 18 | 13 | 18 | 17 | 18 | 17 | 3 | 17 | 15 | 18 | 14 | 12 | 14 | 13 | 12 | 14 | 11 | 13 | 13 | 13 | 12 | 18 | 19 | 17 | 6 | 15 | 12 | 13 | 16 | 16 | 16 | 16 | 14 | 15 | 15 | 14 | 14 | 5 | 13 | 2 | 19 | 18 | 18 | 13 | 18 | 19 | 17 | 19 | 18 | 17 | 18 | 19 | 19 | 13 | 12 | 17 | 18 | 15 |
| P7 | 17 | 16 | 20 | 5 | 19 | 17 | 18 | 16 | 18 | 18 | 18 | 18 | 4 | 18 | 15 | 19 | 16 | 16 | 15 | 15 | 15 | 16 | 11 | 11 | 10 | 10 | 16 | 19 | 17 | 18 | 1 | 16 | 10 | 12 | 14 | 16 | 15 | 16 | 16 | 15 | 16 | 16 | 15 | 3 | 11 | 7 | 19 | 18 | 18 | 16 | 17 | 18 | 19 | 18 | 19 | 18 | 17 | 18 | 19 | 11 | 9 | 17 | 19 | 16 |
| P8 | 17 | 16 | 16 | 4 | 12 | 24 | 16 | 13 | 24 | 22 | 21 | 23 | 4 | 16 | 16 | 16 | 15 | 15 | 13 | 14 | 14 | 17 | 15 | 10 | 15 | 16 | 13 | 16 | 13 | 14 | 5 | 10 | 4 | 5 | 15 | 15 | 9 | 15 | 17 | 15 | 15 | 23 | 16 | 6 | 5 | 7 | 16 | 16 | 16 | 14 | 15 | 21 | 21 | 16 | 16 | 25 | 16 | 15 | 16 | 16 | 4 | 18 | 19 | 15 |
| P9 | 12 | 8 | 11 | 3 | 11 | 12 | 12 | 9 | 11 | 12 | 11 | 12 | 2 | 11 | 46 | 11 | 9 | 7 | 8 | 7 | 10 | 46 | 7 | 45 | 6 | 7 | 9 | 11 | 11 | 12 | 2 | 7 | 6 | 6 | 8 | 9 | 7 | 8 | 11 | 9 | 11 | 46 | 10 | 2 | 6 | 3 | 46 | 12 | 11 | 6 | 10 | 45 | 45 | 11 | 11 | 47 | 12 | 11 | 12 | 6 | 5 | 46 | 45 | 10 |
| P10 | 20 | 16 | 18 | 4 | 18 | 18 | 17 | 13 | 18 | 19 | 17 | 18 | 4 | 19 | 16 | 19 | 18 | 13 | 13 | 13 | 14 | 13 | 12 | 11 | 11 | 11 | 12 | 18 | 18 | 19 | 2 | 16 | 12 | 11 | 16 | 17 | 17 | 17 | 17 | 17 | 17 | 16 | 17 | 3 | 12 | 6 | 16 | 17 | 18 | 13 | 17 | 17 | 19 | 18 | 18 | 18 | 18 | 18 | 17 | 11 | 12 | 19 | 19 | 17 |
| P11 | 17 | 17 | 18 | 7 | 18 | 18 | 18 | 15 | 19 | 20 | 18 | 20 | 5 | 18 | 16 | 20 | 14 | 13 | 13 | 15 | 14 | 14 | 12 | 10 | 11 | 11 | 15 | 18 | 18 | 18 | 2 | 16 | 11 | 10 | 17 | 17 | 17 | 16 | 15 | 14 | 15 | 14 | 13 | 1 | 10 | 6 | 18 | 18 | 18 | 15 | 18 | 18 | 17 | 17 | 18 | 18 | 19 | 18 | 18 | 11 | 12 | 18 | 18 | 15 |
| P12 | 18 | 14 | 18 | 3 | 17 | 18 | 18 | 15 | 18 | 18 | 18 | 18 | 2 | 19 | 15 | 18 | 17 | 15 | 15 | 15 | 16 | 15 | 12 | 11 | 12 | 13 | 16 | 18 | 18 | 19 | 7 | 14 | 13 | 11 | 14 | 14 | 15 | 15 | 17 | 15 | 16 | 17 | 18 | 4 | 10 | 3 | 18 | 19 | 19 | 16 | 17 | 18 | 18 | 18 | 19 | 19 | 18 | 18 | 19 | 11 | 11 | 18 | 17 | 16 |
| P13 | 13 | 12 | 14 | 2 | 14 | 15 | 14 | 12 | 15 | 13 | 14 | 15 | 4 | 14 | 12 | 0 | 0 | 12 | 12 | 13 | 12 | 13 | 11 | 11 | 11 | 11 | 0 | 14 | 0 | 14 | 5 | 13 | 10 | 0 | 12 | 11 | 0 | 13 | 13 | 13 | 13 | 13 | 14 | 5 | 11 | 0 | 15 | 15 | 14 | 12 | 13 | 13 | 14 | 14 | 13 | 14 | 13 | 15 | 14 | 11 | 11 | 14 | 15 | 14 |

**P1, calls by job:** LakesideSweep 20, CateringDrop 19, ContractDetail 19, CopperSpoonSweep 19, EventSetup 19, ForecourtWash 19, StarLaundrySweep 19, TravelCenterWindows 19, WillowYardOne 19, WillowYardTwo 19, BrightwaterSweep 18, CollectionRoute 18, EventServing 18, EventTearDown 18, ExteriorDetail 18, GarmentCollection 18, LinenDelivery 18, LinenRound 18, PressureWashing 18, SpaWindows 18, TownHallDocuments 18, TownHallForecourtLeaves 18, TownHallLawn 18, TownHallPorticoWash 18, TravelCenterLawn 18, SawyerApronWash 17, SpaVacuumBayWash 17, TownHallSweep 17, TruckParkingCleanupA 17, TruckStopCleaning 17, ProduceWindows 16, SawyerCarParkWashSouth 16, SawyerForecourtLeaves 16, SawyerStoreSweep 16, CarTrunkOrders 15, FrontageLeaves 15, HartwellRestock 15, ProduceRackSweep 15, ProduceRound 15, SawyerCarParkWashNorth 15, YardCleanup 15, JunctionOfficeWindows 14, MarketRestock 14, MotorRowParcelRound 14, ProduceForecourtWash 14, DryGoodsRun 13, HarvestApronWashNorth 13, HarvestApronWashSouth 13, HarvestLotCleanup 13, HarvestStripLeaves 13, JunctionForecourtLeaves 13, JunctionTruckCourtCleanup 13, KitchenSupply 13, ShopParcels 13, WarehouseSweep 13, WestParcelRound 13, HarvestCrossAisleSweep 12, JunctionApronWash 12, ParcelRound 12, StorefrontWindows 12, CollectionDetail 7, MixedRoute 7, CenterGardening 6, FleetDetail 6, HomeCleaning 5, ShowroomDetail 3, LotDetail 2, ServiceDetail 2.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 96% | 2634 |
| P2 | 1000 | 97% | 2650 |
| P3 | 1000 | 97% | 2650 |
| P4 | 1000 | 97% | 2638 |
| P5 | 1000 | 96% | 2638 |
| P6 | 953 | 100% | 2456 |
| P7 | 722 | 97% | 2065 |
| P8 | 1000 | 94% | 2703 |
| P9 | 1000 | 93% | 2644 |
| P10 | 1000 | 96% | 2627 |
| P11 | 958 | 100% | 2478 |
| P12 | 975 | 100% | 2519 |
| P13 | 1000 | 71% | 3064 |

**P10, Westbridge introductions:** .

**P11, Westbridge introductions:** .

**P12, Westbridge introductions:** .

## 3. 200 sessions of 50 calls, like Julie's

An existing player who has just reached Level 13: every Maplewood customer and every Level 12 Westbridge customer known, their jobs done, Level 13's introductions starting now; the bike with basket and panniers. (Below, "Julie's session" is her Level 11 report.)

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 48.4 (47–49) | 41.4 | 7.0 | 16.0% | 128 |
| S2. Accepts every call, on the Cleaning course | 47.1 (46–48) | 40.0 | 7.1 | 21.5% | 132 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 48.4 (47–49) | 41.3 | 7.1 | 17.0% | 98 |
| S4. Settled save (everyone met), accepts every call | 48.4 (47–49) | 41.4 | 6.9 | 16.0% | 129 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 48.3 (47–49) | 41.5 | 6.9 | 17.0% | 123 |
| S6. Julie's way, every Maplewood call declined | 48.3 (47–49) | 41.6 | 6.8 | 14.0% | 123 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 48.2 (47–49) | 40.7 | 7.4 | 18.5% | 122 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 0 | 0.5% | 0 | 0.0% | 0.0% | 0.0% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 0 | 0.0% | 0 | 0.0% | 0.0% | 0.0% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 1.0% | 0 | 0.0% | 0 | 0.0% | 0.0% | 0.0% |
| S4. Settled save (everyone met), accepts every call | 0.0% | 50 | 0.5% | 50 | 0.0% | 0.0% | 0.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 0 | 1.5% | 0 | 0.0% | 0.0% | 0.0% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 0 | 1.0% | 0 | 0.0% | 0.0% | 0.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 0 | 0.5% | 0 | 0.0% | 0.0% | 0.0% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 0.0% | 14.1% | 0.5% | 3.0 | 0 | – (already met) |
| S2. Accepts every call, on the Cleaning course | 0.0% | 0.0% | 13.5% | 2.7% | 2.9 | 0 | – (already met) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 0.0% | 14.1% | 0.7% | 3.0 | 0 | – (already met) |
| S4. Settled save (everyone met), accepts every call | 0.0% | 0.0% | 14.3% | 0.6% | 2.9 | 0 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 0.0% | 14.4% | 0.6% | 3.0 | 0 | – (already met) |
| S6. Julie's way, every Maplewood call declined | 0.0% | 0.0% | 14.4% | 0.6% | 3.0 | 0 | – (already met) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 0.0% | 14.4% | 0.8% | 3.0 | 0 | – (already met) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (60 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 60 | MotorRowParcelRound 39.5% | ShopParcels 47.0% | 27 / 32 / 56 | 2; 3; 4 | 95.0% | 96.0% | 5: Quinn 37.0% – Young 44.5% |
| S2. Accepts every call, on the Cleaning course | 60 | WestParcelRound 29.5% | ShopParcels 31.5% | 29 / 41 / 53 | 3; 4; 4 | 89.5% | 96.5% | 5: Turner 41.0% – Young 48.5% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 60 | JunctionOfficeWindows 44.5% | JunctionForecourtLeaves 47.5% | 22 / 31 / 55 | 2; 3; 4 | 95.5% | 95.5% | 5: Jensen 38.5% – Quinn 42.0% |
| S4. Settled save (everyone met), accepts every call | 60 | HarvestCrossAisleSweep 50.5% | KitchenSupply 51.0% | 24 / 33 / 58 | 2; 3; 4 | 96.0% | 95.5% | 5: Young 38.0% – Jensen 45.5% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 60 | WestParcelRound 44.5% | MotorRowParcelRound 46.5% | 26 / 29 / 55 | 2; 3; 4 | 96.0% | 95.5% | 5: Turner 33.0% – Jensen 45.5% |
| S6. Julie's way, every Maplewood call declined | 60 | JunctionApronWash 46.5% | WestParcelRound 46.5% | 27 / 29 / 55 | 2; 3; 4 | 96.0% | 96.0% | 5: Turner 33.0% – Young 45.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 57 | ShopParcels 47.5% | WarehouseSweep 48.5% | 24 / 27 / 45 | 3; 3; 4 | 98.0% | 96.5% | 5: Quinn 32.0% – Young 49.0% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| MotorRowParcelRound | 1 | 39.5% | 53.5% | 46.5% |
| ShopParcels | 1 | 47.0% | 56.5% | 50.0% |
| WestParcelRound | 1 | 47.5% | 53.5% | 44.5% |
| DryGoodsRun | 1 | 50.5% | 58.0% | 47.0% |
| JunctionTruckCourtCleanup | 1 | 51.5% | 60.5% | 58.0% |
| WarehouseSweep | 1 | 52.0% | 52.5% | 56.5% |
| HarvestCrossAisleSweep | 1 | 52.5% | 50.5% | 56.0% |
| JunctionForecourtLeaves | 1 | 53.0% | 54.0% | 52.5% |
| JunctionOfficeWindows | 1 | 54.0% | 56.5% | 56.0% |
| HarvestApronWashNorth | 1 | 55.0% | 61.5% | 57.5% |
| JunctionApronWash | 1 | 55.5% | 58.5% | 47.0% |
| StorefrontWindows | 1 | 55.5% | 61.5% | 58.0% |
| HarvestLotCleanup | 1 | 57.5% | 58.5% | 59.0% |
| HarvestStripLeaves | 1 | 57.5% | 66.5% | 55.0% |
| SawyerStoreSweep | 1 | 58.0% | 60.5% | 57.0% |
| YardCleanup | 1 | 59.5% | 63.0% | 63.0% |
| HarvestApronWashSouth | 1 | 60.0% | 61.0% | 55.5% |
| ProduceWindows | 1 | 60.0% | 68.0% | 63.0% |
| SawyerCarParkWashNorth | 1 | 60.5% | 63.5% | 63.5% |
| SawyerCarParkWashSouth | 1 | 60.5% | 64.0% | 55.0% |
| SawyerApronWash | 1 | 61.0% | 65.5% | 58.0% |
| FrontageLeaves | 1 | 61.5% | 70.5% | 63.0% |
| MarketRestock | 1 | 62.5% | 60.0% | 67.0% |
| SawyerForecourtLeaves | 1 | 62.5% | 61.0% | 57.0% |
| CarTrunkOrders | 1 | 63.5% | 67.0% | 60.0% |
| ProduceForecourtWash | 1 | 63.5% | 69.5% | 62.5% |
| TravelCenterWindows | 1 | 64.5% | 67.0% | 68.0% |
| BrightwaterSweep | 1 | 67.5% | 69.0% | 70.5% |
| ProduceRackSweep | 1 | 67.5% | 65.0% | 63.5% |
| TruckStopCleaning | 1 | 68.0% | 73.5% | 72.0% |
| TownHallPorticoWash | 1 | 68.5% | 77.5% | 73.5% |
| TownHallDocuments | 1 | 69.0% | 70.5% | 71.0% |
| TravelCenterLawn | 1 | 70.5% | 72.0% | 71.0% |
| ForecourtWash | 1 | 71.5% | 74.5% | 79.5% |
| StarLaundrySweep | 1 | 71.5% | 76.5% | 75.5% |
| CollectionRoute | 1 | 72.0% | 72.0% | 72.5% |
| TruckParkingCleanupA | 1 | 72.0% | 73.0% | 73.0% |
| KitchenSupply | 1 | 72.5% | 51.0% | 73.0% |
| EventServing | 1 | 73.0% | 76.0% | 75.0% |
| EventTearDown | 1 | 73.0% | 79.0% | 83.0% |
| CateringDrop | 1 | 73.5% | 74.0% | 76.5% |
| TownHallSweep | 1 | 73.5% | 65.0% | 73.5% |
| LinenRound | 1 | 75.0% | 72.0% | 68.0% |
| ContractDetail | 1 | 75.5% | 73.0% | 74.5% |
| CopperSpoonSweep | 1 | 75.5% | 71.0% | 81.0% |
| SpaVacuumBayWash | 1 | 75.5% | 73.0% | 78.5% |
| EventSetup | 1 | 76.5% | 77.5% | 74.0% |
| ParcelRound | 1 | 76.5% | 53.5% | 71.0% |
| TownHallLawn | 1 | 76.5% | 77.5% | 73.5% |
| TownHallForecourtLeaves | 1 | 77.0% | 71.5% | 77.5% |
| HartwellRestock | 1 | 77.5% | 63.5% | 75.5% |
| LakesideSweep | 1 | 77.5% | 77.0% | 78.5% |
| WillowYardOne | 1 | 77.5% | 75.5% | 73.5% |
| SpaWindows | 1 | 78.5% | 72.0% | 77.0% |
| ExteriorDetail | 1 | 79.0% | 74.5% | 71.0% |
| WillowYardTwo | 1 | 79.5% | 80.0% | 76.0% |
| ProduceRound | 1 | 82.0% | 63.0% | 79.5% |
| LinenDelivery | 1 | 90.0% | 75.5% | 86.0% |
| GarmentCollection | 1 | 91.5% | 72.5% | 87.5% |
| DealerDetails | 5 | 100.0% | 100.0% | 100.0% |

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

**12 of 18 pass.**

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job type rings (at least 10 times in each Level 13 1,000-call profile but P8, P9; a family is one job type) | ❌ fail | fewest: 9 (WestParcelRound in P7); in P8, P9: 4 (WestParcelRound in P8); the fewest one job of a shared type: 0 (LotDetail in P2) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ❌ fail | 71% (P13) to 97% (P3) |
| R3 | Each built Westbridge job type rings in at least 1 in 3 of fifty-call sessions (Julie lowered it from 60%, 2026-12-24), and none gets more than 4 calls in 9 of 10 (S1, S4, S5) | ✅ pass | S1: lowest 39.5%, most of one type 3 (90th percentile); S4: lowest 50.5%, most of one type 3 (90th percentile); S5: lowest 44.5%, most of one type 3 (90th percentile); every job type together: 0% (S1), 0% (S4), 0% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 0.5%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ❌ fail | lowest Maplewood share 3% (P3); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ❌ fail | P2 97%, P3 97%; Cleaning 48% of P8's calls (50% in P1); Landscaping 50% of P9's (17% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | +0.8 and -0.6 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 13 (S1): every Level 13 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ❌ fail | met by 0 min (0% of sessions); first call at 0 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Collins in P4, Maplewood), in 550 picks; over 1000-call sessions 3.11× (Russo in P1, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 7.49× (Collins in P9, Maplewood) |
| R12 | Every Level 13 Westbridge customer with a job of their own calls in 9 of 10 fifty-call sessions, each on their own, and each customer sharing a job type in at least 1 of 3 (S1, S5) | ❌ fail | own job, lowest: S1 Parker 98.5%, S5 Moretti 98.0% (under 9 in 10: S1 none; S5 none); the four lowest: S1 Parker 98.5%, Moretti 99.0%, Becker 99.5%, Dawson 99.5%; S5 Moretti 98.0%, Delgado 98.5%, Parker 99.5%, Vasquez 99.5%; shared type, lowest: S1 Quinn 37.0%, S5 Turner 33.0%; for information, sessions in which every own-job customer called (the reading before 2026-12-24): S1 96.0%, S5 95.5% |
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
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 95% | 9.3% | 0.4–9.3% | 2.16× (Alvarez) | 0 |
| Gameplay's Studio save (the six others met, one job each) | 95% | 9.4% | 0.5–9.3% | 2.04× (Alvarez) | 0 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 14 | Grant 0.4%, 2.00× | Russo 0.4%, 2.00× | Wilson 0.1%, 0.60× |
| Westbridge | 16 | Becker 12.2%, 2.00× | Hayes 12.2%, 2.00× | Young 1.6%, 0.26× |

