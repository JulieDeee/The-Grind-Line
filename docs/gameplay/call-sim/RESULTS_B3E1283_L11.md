# Call-selection simulation: rules at b3e1283

Source: b3e1283 (HEAD b3e1283). Level 11. Version 6 window on: true. 1000 calls a profile; 200 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 173. CallService.offersFor gives 87 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **66**: 11 Maplewood, 55 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 55 in 66 = 83%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 63 |
| can ring | 87 |
| job above the player's level | 23 |

Maplewood jobs that can ring: CenterGardening, FencePainting, GroundsGardening, GroundsMowing, HardwareRoute, HomeCleaning, HouseCleaning, LeafBlowing, MixedRoute, PressureWashing, WindowCleaning.

**Westbridge, job by job:**

| Customer | Job | Level | Can ring? |
|---|---|---|---|
| Becker (Harvest Foods) | DryGoodsRun | 12 | job above the player's level |
| Becker (Harvest Foods) | HarvestAisleSweep | 11 | yes |
| Becker (Harvest Foods) | HarvestApronWashNorth | 11 | yes |
| Becker (Harvest Foods) | HarvestApronWashSouth | 11 | yes |
| Becker (Harvest Foods) | HarvestCrossAisleSweep | 11 | yes |
| Becker (Harvest Foods) | HarvestLotCleanup | 11 | yes |
| Becker (Harvest Foods) | HarvestServiceWash | 11 | yes |
| Becker (Harvest Foods) | HarvestStripLeaves | 11 | yes |
| Becker (Harvest Foods) | KitchenSupply | 13 | job above the player's level |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallPorticoWash | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | yes |
| Chen (Star Laundry) | CollectionRoute | 12 | job above the player's level |
| Chen (Star Laundry) | GarmentCollection | 13 | job above the player's level |
| Chen (Star Laundry) | StarLaundrySweep | 12 | job above the player's level |
| Chen (Star Laundry) | WillowYardOne | 12 | job above the player's level |
| Dawson (Westbridge Travel Center) | DieselLaneWashD1 | 11 | yes |
| Dawson (Westbridge Travel Center) | DieselLaneWashD2 | 11 | yes |
| Dawson (Westbridge Travel Center) | ForecourtWash | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterLawn | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterShopSweep | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterWindows | 11 | yes |
| Dawson (Westbridge Travel Center) | TruckParkingCleanupA | 11 | yes |
| Dawson (Westbridge Travel Center) | TruckParkingCleanupB | 11 | yes |
| Dawson (Westbridge Travel Center) | TruckStopCleaning | 12 | job above the player's level |
| Delgado (Precision Auto Spa) | ContractDetail | 11 | yes |
| Delgado (Precision Auto Spa) | ExteriorDetail | 11 | yes |
| Delgado (Precision Auto Spa) | SpaPayLaneWash | 11 | yes |
| Delgado (Precision Auto Spa) | SpaVacuumBayWash | 11 | yes |
| Delgado (Precision Auto Spa) | SpaWindows | 11 | yes |
| Ellis (Westbridge Auto Service) | ServiceDetail | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionApronWash | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionForecourtLeaves | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionOfficeWindows | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionRearLaneCleanup | 11 | yes |
| Hayes (Junction Freight & Parcel) | JunctionTruckCourtCleanup | 11 | yes |
| Hayes (Junction Freight & Parcel) | MotorRowParcelRound | 11 | yes |
| Hayes (Junction Freight & Parcel) | ParcelRound | 13 | job above the player's level |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Hayes (Junction Freight & Parcel) | WestParcelRound | 11 | yes |
| Jensen (Motor Row Collision & Recovery) | CollectionDetail | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | job above the player's level |
| Moretti (The Copper Spoon) | CopperSpoonSweep | 12 | job above the player's level |
| Moretti (The Copper Spoon) | EventServing | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | CarTrunkOrders | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceApronWashNorth | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceApronWashSouth | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceLotCleanup | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRound | 13 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceStagingSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceWindows | 11 | yes |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | job above the player's level |
| Parker (Lakeside Event Rentals) | EventTearDown | 12 | job above the player's level |
| Parker (Lakeside Event Rentals) | LakesideSweep | 12 | job above the player's level |
| Quinn (Premier Automotive) | ShowroomDetail | 11 | yes |
| Sawyer (Sawyer Lumber) | HartwellRestock | 13 | job above the player's level |
| Sawyer (Sawyer Lumber) | SawyerApronWash | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashNorth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashSouth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStaffLotCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStoreSweep | 11 | yes |
| Sawyer (Sawyer Lumber) | YardCleanup | 11 | yes |
| Turner (Westbridge Commercial Motors) | FleetDetail | 11 | yes |
| Vasquez (Brightwater Linen) | BrightwaterSweep | 12 | job above the player's level |
| Vasquez (Brightwater Linen) | LinenDelivery | 13 | job above the player's level |
| Vasquez (Brightwater Linen) | LinenRound | 12 | job above the player's level |
| Vasquez (Brightwater Linen) | WillowYardTwo | 12 | job above the player's level |
| Young (Economy Motors) | LotDetail | 11 | yes |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 61 | 5 |
| Bike, nothing fitted | 0 | 61 | 5 |
| Bike and basket | 2 | 62 | 4 |
| Bike, basket and panniers | 4 | 66 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 73% (727 of 1000) | 66 (11 + 55) | 28 (12) | 0% | 2% | 2 | 1 | 5 | 21 |
| P2 | Settled: no bike (no cargo), accepts every call | 70% (699 of 1000) | 61 (9 + 52) | 28 (12) | 1% | 5% | 2 | 1 | 6 | 22 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 69% (693 of 1000) | 61 (9 + 52) | 28 (12) | 1% | 4% | 2 | 1 | 6 | 21 |
| P4 | Settled: bike with the basket only | 72% (724 of 1000) | 62 (10 + 52) | 28 (12) | 0% | 2% | 2 | 1 | 5 | 22 |
| P5 | Settled: standing in Westbridge at the start | 72% (716 of 1000) | 66 (11 + 55) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 21 |
| P6 | Settled: declines every Maplewood call | 72% (718 of 1000) | 64 (11 + 53) | 26 (10) | 0% | 2% | 2 | 1 | 4 | 32 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 71% (710 of 1000) | 66 (11 + 55) | 28 (12) | 0% | 2% | 2 | 1 | 5 | 28 |
| P8 | Settled: on the Cleaning course | 70% (696 of 1000) | 66 (11 + 55) | 28 (12) | 1% | 4% | 2 | 1 | 6 | 22 |
| P9 | Settled: Preferred Work Landscaping | 71% (709 of 1000) | 65 (11 + 54) | 26 (11) | 0% | 2% | 2 | 1 | 5 | 21 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 72% (722 of 1000) | 66 (11 + 55) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 21 |
| P11 | Just reached Level 11, declines every Maplewood call | 72% (715 of 1000) | 66 (11 + 55) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 32 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 72% (717 of 1000) | 66 (11 + 55) | 27 (12) | 0% | 2% | 2 | 1 | 5 | 31 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 71% (707 of 1000) | 63 (6 + 57) | 29 (15) | 0% | 4% | 2 | 1 | 4 | 20 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Becker 12% | Dawson 12% | 23% | 3 | 1 |
| P2 | Ortiz 11% | Dawson 11% | 23% | 3 | 1 |
| P3 | Dawson 11% | Becker 11% | 22% | 3 | 1 |
| P4 | Sawyer 12% | Becker 11% | 23% | 3 | 1 |
| P5 | Dawson 12% | Becker 11% | 23% | 3 | 1 |
| P6 | Becker 11% | Dawson 11% | 22% | 3 | 1 |
| P7 | Becker 12% | Hayes 11% | 23% | 3 | 1 |
| P8 | Hayes 11% | Becker 10% | 21% | 3 | 1 |
| P9 | Dawson 13% | Bennett 11% | 23% | 3 | 1 |
| P10 | Hayes 11% | Ortiz 11% | 22% | 3 | 1 |
| P11 | Hayes 12% | Dawson 11% | 23% | 3 | 1 |
| P12 | Sawyer 11% | Hayes 11% | 22% | 3 | 1 |
| P13 | Hayes 9% | Becker 9% | 17% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | CollectionDetail | ContractDetail | DieselLaneWashD1 | DieselLaneWashD2 | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | HarvestAisleSweep | HarvestApronWashNorth | HarvestApronWashSouth | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestServiceWash | HarvestStripLeaves | JunctionApronWash | JunctionForecourtLeaves | JunctionOfficeWindows | JunctionRearLaneCleanup | JunctionTruckCourtCleanup | LotDetail | MotorRowParcelRound | ProduceApronWashNorth | ProduceApronWashSouth | ProduceForecourtWash | ProduceLotCleanup | ProduceRackSweep | ProduceStagingSweep | ProduceWindows | SawyerApronWash | SawyerCarParkCleanup | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStaffLotCleanup | SawyerStoreSweep | ServiceDetail | ShowroomDetail | SpaPayLaneWash | SpaVacuumBayWash | SpaWindows | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | TravelCenterLawn | TravelCenterShopSweep | TravelCenterWindows | TruckParkingCleanupA | TruckParkingCleanupB | WarehouseSweep | WestParcelRound | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 1 | 16 | 14 | 15 | 17 | 6 | 16 | 14 | 15 | 14 | 15 | 16 | 16 | 14 | 13 | 14 | 14 | 12 | 12 | 14 | 5 | 12 | 13 | 13 | 12 | 13 | 14 | 12 | 15 | 13 | 13 | 13 | 15 | 14 | 13 | 14 | 2 | 4 | 16 | 15 | 15 | 14 | 15 | 16 | 15 | 16 | 17 | 14 | 14 | 15 | 14 | 15 | 13 | 12 | 13 |
| P2 | 4 | 15 | 15 | 14 | 15 | 1 | 13 | 15 | 14 | 13 | 14 | 13 | 14 | 13 | 13 | 15 | 15 | 14 | 16 | 17 | 5 | 0 | 14 | 15 | 13 | 13 | 15 | 15 | 14 | 14 | 14 | 14 | 13 | 14 | 14 | 14 | 6 | 2 | 16 | 16 | 15 | 15 | 0 | 15 | 16 | 16 | 16 | 14 | 14 | 15 | 15 | 13 | 17 | 0 | 14 |
| P3 | 6 | 16 | 14 | 14 | 17 | 6 | 13 | 13 | 14 | 14 | 14 | 14 | 14 | 13 | 13 | 17 | 18 | 17 | 17 | 17 | 4 | 0 | 13 | 13 | 13 | 13 | 13 | 13 | 12 | 12 | 13 | 13 | 11 | 12 | 12 | 11 | 2 | 1 | 17 | 17 | 16 | 13 | 0 | 17 | 17 | 18 | 17 | 14 | 13 | 15 | 14 | 13 | 17 | 0 | 13 |
| P4 | 3 | 16 | 15 | 14 | 17 | 3 | 13 | 14 | 14 | 13 | 15 | 15 | 14 | 14 | 14 | 16 | 18 | 15 | 17 | 17 | 1 | 0 | 13 | 16 | 14 | 14 | 14 | 14 | 14 | 15 | 15 | 14 | 15 | 14 | 15 | 15 | 6 | 5 | 16 | 16 | 17 | 14 | 0 | 17 | 17 | 17 | 17 | 15 | 14 | 14 | 14 | 13 | 17 | 0 | 15 |
| P5 | 6 | 16 | 16 | 16 | 16 | 4 | 15 | 12 | 14 | 13 | 14 | 13 | 14 | 13 | 14 | 15 | 14 | 14 | 12 | 12 | 3 | 13 | 11 | 12 | 13 | 13 | 12 | 12 | 12 | 13 | 12 | 13 | 14 | 13 | 14 | 12 | 1 | 4 | 15 | 16 | 16 | 14 | 16 | 15 | 17 | 17 | 15 | 16 | 15 | 15 | 16 | 15 | 13 | 12 | 13 |
| P6 | 8 | 17 | 14 | 14 | 16 | 6 | 13 | 14 | 14 | 14 | 14 | 15 | 15 | 13 | 14 | 13 | 13 | 12 | 14 | 12 | 0 | 14 | 12 | 13 | 12 | 13 | 12 | 13 | 13 | 13 | 14 | 14 | 13 | 14 | 14 | 14 | 0 | 4 | 16 | 17 | 16 | 15 | 16 | 17 | 16 | 15 | 16 | 14 | 14 | 14 | 14 | 13 | 12 | 13 | 13 |
| P7 | 5 | 15 | 14 | 15 | 16 | 4 | 13 | 13 | 14 | 15 | 15 | 14 | 17 | 14 | 16 | 14 | 14 | 14 | 13 | 13 | 2 | 15 | 11 | 12 | 12 | 13 | 12 | 11 | 11 | 14 | 12 | 12 | 14 | 15 | 13 | 13 | 3 | 2 | 15 | 16 | 15 | 14 | 16 | 16 | 16 | 14 | 15 | 14 | 14 | 13 | 13 | 13 | 14 | 14 | 13 |
| P8 | 10 | 26 | 9 | 9 | 26 | 6 | 9 | 34 | 10 | 10 | 9 | 9 | 10 | 9 | 35 | 8 | 20 | 10 | 9 | 9 | 10 | 21 | 9 | 10 | 9 | 9 | 9 | 10 | 10 | 9 | 10 | 9 | 8 | 36 | 10 | 9 | 4 | 8 | 9 | 9 | 9 | 9 | 18 | 18 | 18 | 9 | 10 | 34 | 9 | 8 | 10 | 10 | 9 | 21 | 9 |
| P9 | 0 | 10 | 8 | 7 | 10 | 2 | 8 | 40 | 8 | 8 | 8 | 9 | 8 | 8 | 41 | 8 | 41 | 9 | 8 | 7 | 3 | 8 | 8 | 6 | 8 | 8 | 7 | 6 | 7 | 8 | 9 | 8 | 8 | 41 | 9 | 8 | 4 | 2 | 10 | 41 | 10 | 7 | 8 | 41 | 40 | 9 | 9 | 41 | 41 | 7 | 8 | 7 | 7 | 8 | 9 |
| P10 | 5 | 15 | 13 | 14 | 17 | 4 | 13 | 13 | 13 | 13 | 12 | 11 | 13 | 13 | 13 | 14 | 16 | 14 | 14 | 14 | 6 | 14 | 13 | 13 | 15 | 14 | 14 | 14 | 13 | 13 | 12 | 13 | 14 | 14 | 13 | 14 | 2 | 2 | 17 | 17 | 17 | 12 | 17 | 19 | 17 | 16 | 18 | 13 | 13 | 13 | 13 | 13 | 14 | 13 | 13 |
| P11 | 2 | 15 | 13 | 14 | 15 | 4 | 14 | 13 | 14 | 13 | 14 | 14 | 13 | 14 | 13 | 15 | 15 | 15 | 14 | 14 | 4 | 15 | 13 | 14 | 13 | 13 | 13 | 14 | 14 | 12 | 13 | 13 | 12 | 13 | 14 | 13 | 3 | 4 | 15 | 16 | 15 | 13 | 15 | 16 | 15 | 14 | 15 | 14 | 14 | 15 | 14 | 14 | 14 | 15 | 13 |
| P12 | 4 | 16 | 13 | 14 | 16 | 4 | 13 | 13 | 14 | 13 | 13 | 13 | 13 | 13 | 14 | 13 | 14 | 14 | 13 | 14 | 2 | 13 | 13 | 14 | 14 | 13 | 13 | 13 | 13 | 14 | 15 | 13 | 15 | 14 | 14 | 14 | 4 | 3 | 14 | 16 | 16 | 15 | 16 | 16 | 16 | 15 | 16 | 14 | 13 | 12 | 14 | 14 | 13 | 15 | 14 |
| P13 | 2 | 15 | 0 | 0 | 15 | 4 | 14 | 12 | 0 | 12 | 12 | 13 | 12 | 0 | 13 | 11 | 11 | 11 | 0 | 11 | 5 | 10 | 0 | 0 | 12 | 0 | 11 | 0 | 13 | 13 | 0 | 13 | 13 | 13 | 0 | 14 | 5 | 0 | 0 | 15 | 15 | 12 | 13 | 13 | 14 | 14 | 13 | 14 | 0 | 13 | 15 | 0 | 11 | 11 | 14 |

**P1, calls by job:** FencePainting 40, HouseCleaning 40, PressureWashing 40, HomeCleaning 39, MixedRoute 24, ExteriorDetail 17, HardwareRoute 17, LeafBlowing 17, TownHallSweep 17, ContractDetail 16, ForecourtWash 16, HarvestCrossAisleSweep 16, HarvestLotCleanup 16, SpaPayLaneWash 16, TownHallForecourtLeaves 16, TownHallPorticoWash 16, DieselLaneWashD2 15, GroundsGardening 15, GroundsMowing 15, HarvestAisleSweep 15, HarvestApronWashSouth 15, ProduceWindows 15, SawyerCarParkWashSouth 15, SpaVacuumBayWash 15, SpaWindows 15, TownHallDocuments 15, TownHallLawn 15, TravelCenterWindows 15, TruckParkingCleanupB 15, DieselLaneWashD1 14, FrontageLeaves 14, HarvestApronWashNorth 14, HarvestServiceWash 14, JunctionApronWash 14, JunctionForecourtLeaves 14, JunctionTruckCourtCleanup 14, ProduceRackSweep 14, SawyerForecourtLeaves 14, SawyerStoreSweep 14, StorefrontWindows 14, TravelCenterLawn 14, TravelCenterShopSweep 14, TruckParkingCleanupA 14, CenterGardening 13, HarvestStripLeaves 13, ProduceApronWashNorth 13, ProduceApronWashSouth 13, ProduceLotCleanup 13, SawyerApronWash 13, SawyerCarParkCleanup 13, SawyerCarParkWashNorth 13, SawyerStaffLotCleanup 13, WarehouseSweep 13, WindowCleaning 13, YardCleanup 13, JunctionOfficeWindows 12, JunctionRearLaneCleanup 12, MotorRowParcelRound 12, ProduceForecourtWash 12, ProduceStagingSweep 12, WestParcelRound 12, FleetDetail 6, LotDetail 5, ShowroomDetail 4, ServiceDetail 2, CollectionDetail 1.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 73% | 2801 |
| P2 | 1000 | 70% | 2780 |
| P3 | 1000 | 69% | 2801 |
| P4 | 1000 | 72% | 2780 |
| P5 | 1000 | 72% | 2816 |
| P6 | 718 | 100% | 1869 |
| P7 | 722 | 71% | 2172 |
| P8 | 1000 | 70% | 2732 |
| P9 | 1000 | 71% | 2818 |
| P10 | 1000 | 72% | 2791 |
| P11 | 715 | 100% | 1865 |
| P12 | 738 | 97% | 1941 |
| P13 | 1000 | 71% | 3064 |

**P10, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 39 min, Jensen at 39 min, Quinn at 39 min, Turner at 39 min, Young at 39 min.

**P11, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 39 min, Jensen at 39 min, Quinn at 39 min, Turner at 39 min, Young at 39 min.

**P12, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Delgado at 16 min, Dawson at 20 min, Ellis at 25 min, Jensen at 25 min, Quinn at 25 min, Turner at 25 min, Young at 25 min.

## 3. 200 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 35.0 (30–39) | 32.3 | 2.7 | 4.5% | 138 |
| S2. Accepts every call, on the Cleaning course | 34.6 (31–39) | 29.4 | 5.2 | 29.5% | 136 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 34.8 (30–39) | 31.6 | 3.3 | 8.5% | 105 |
| S4. Settled save (everyone met), accepts every call | 35.2 (31–39) | 31.1 | 4.1 | 8.0% | 137 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 35.0 (31–39) | 32.5 | 2.4 | 1.0% | 96 |
| S6. Julie's way, every Maplewood call declined | 35.2 (31–39) | 32.7 | 2.5 | 0.5% | 91 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 34.1 (30–38) | 31.5 | 2.6 | 4.5% | 92 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 50 | 1.0% | 44 | 0.0% | 0.0% | 0.0% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 50 | 0.0% | 45 | 0.0% | 0.0% | 3.0% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 50 | 0.5% | 43 | 0.0% | 0.0% | 0.0% |
| S4. Settled save (everyone met), accepts every call | 0.0% | 50 | 0.0% | 50 | 0.0% | 0.0% | 0.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 50 | 0.0% | 41 | 0.0% | 0.0% | 0.0% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 50 | 0.0% | 41 | 0.0% | 0.0% | 0.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 50 | 0.0% | 39 | 0.0% | 0.0% | 0.0% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 1.5% | 13.6% | 7.6% | 3.0 | 1 | 32 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 0.0% | 0.5% | 13.0% | 10.0% | 2.9 | 1 | 31 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 1.0% | 13.8% | 7.5% | 3.0 | 1 | 33 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 0.0% | 0.0% | 14.1% | 7.4% | 2.9 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 1.5% | 14.1% | 7.3% | 3.0 | 1 | 32 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 0.0% | 3.0% | 13.7% | 7.2% | 3.0 | 1 | 31 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 1.5% | 14.1% | 8.2% | 3.0 | 1 | 32 (100.0%) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (51 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 51 | ForecourtWash 41.5% | DieselLaneWashD2 47.5% | 38 / 45 / 49 | 2; 3; 5 | 97.5% | 98.0% | 5: Young 33.5% – Turner 45.0% |
| S2. Accepts every call, on the Cleaning course | 51 | HarvestServiceWash 29.5% | DieselLaneWashD2 30.5% | 38 / 38 / 39 | 3; 5; 6 | 58.5% | 100.0% | 5: Quinn 56.0% – Jensen 63.5% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 51 | JunctionApronWash 43.5% | TravelCenterLawn 43.5% | 40 / 44 / 49 | 2; 3; 4 | 97.0% | 99.5% | 5: Young 33.0% – Ellis 42.5% |
| S4. Settled save (everyone met), accepts every call | 51 | SawyerCarParkWashNorth 44.5% | FrontageLeaves 50.5% | 43 / 50 / 50 | 2; 3; 5 | 99.0% | 100.0% | 5: Ellis 34.0% – Young 41.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 51 | ForecourtWash 47.5% | DieselLaneWashD2 49.0% | 32 / 44 / 49 | 2; 3; 3 | 100.0% | 99.0% | 5: Jensen 34.0% – Quinn 43.0% |
| S6. Julie's way, every Maplewood call declined | 51 | DieselLaneWashD1 47.0% | HarvestApronWashSouth 49.5% | 33 / 43 / 49 | 2; 3; 4 | 98.0% | 100.0% | 5: Young 32.5% – Turner 48.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 48 | DieselLaneWashD1 40.0% | TruckParkingCleanupB 44.0% | 29 / 40 / 44 | 2; 3; 4 | 98.0% | 100.0% | 5: Young 34.5% – Quinn 47.5% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| ForecourtWash | 1 | 41.5% | 51.5% | 47.5% |
| DieselLaneWashD2 | 1 | 47.5% | 53.5% | 49.0% |
| TravelCenterShopSweep | 1 | 48.5% | 60.0% | 52.5% |
| HarvestCrossAisleSweep | 1 | 49.5% | 59.5% | 60.0% |
| DieselLaneWashD1 | 1 | 50.0% | 58.0% | 49.5% |
| HarvestApronWashSouth | 1 | 50.0% | 59.5% | 51.0% |
| StorefrontWindows | 1 | 52.5% | 52.5% | 55.0% |
| TruckParkingCleanupA | 1 | 53.5% | 60.5% | 52.5% |
| WestParcelRound | 1 | 53.5% | 64.5% | 69.0% |
| HarvestApronWashNorth | 1 | 54.0% | 51.0% | 54.5% |
| SawyerApronWash | 1 | 54.0% | 56.5% | 55.5% |
| SawyerCarParkCleanup | 1 | 54.5% | 56.5% | 57.0% |
| HarvestServiceWash | 1 | 55.5% | 54.0% | 51.5% |
| TravelCenterWindows | 1 | 56.0% | 55.0% | 49.0% |
| WarehouseSweep | 1 | 56.0% | 54.0% | 59.5% |
| JunctionOfficeWindows | 1 | 56.5% | 57.5% | 55.0% |
| TravelCenterLawn | 1 | 56.5% | 58.5% | 53.0% |
| HarvestAisleSweep | 1 | 57.0% | 59.0% | 59.5% |
| HarvestStripLeaves | 1 | 57.5% | 56.5% | 60.5% |
| SawyerCarParkWashNorth | 1 | 57.5% | 44.5% | 66.0% |
| SawyerCarParkWashSouth | 1 | 58.0% | 55.0% | 57.5% |
| FrontageLeaves | 1 | 59.0% | 50.5% | 65.5% |
| JunctionRearLaneCleanup | 1 | 59.0% | 64.5% | 54.0% |
| JunctionForecourtLeaves | 1 | 59.5% | 61.5% | 54.5% |
| TruckParkingCleanupB | 1 | 60.0% | 55.5% | 55.5% |
| JunctionApronWash | 1 | 60.5% | 54.0% | 52.5% |
| JunctionTruckCourtCleanup | 1 | 61.0% | 56.5% | 53.5% |
| SawyerForecourtLeaves | 1 | 61.0% | 57.5% | 64.5% |
| SpaPayLaneWash | 1 | 61.0% | 61.0% | 62.5% |
| ProduceRackSweep | 1 | 61.5% | 55.5% | 65.5% |
| YardCleanup | 1 | 61.5% | 54.0% | 63.5% |
| ProduceApronWashNorth | 1 | 62.5% | 59.5% | 65.5% |
| ProduceWindows | 1 | 62.5% | 63.5% | 68.0% |
| SawyerStoreSweep | 1 | 62.5% | 58.5% | 67.5% |
| MotorRowParcelRound | 1 | 63.5% | 61.5% | 64.0% |
| ProduceApronWashSouth | 1 | 63.5% | 53.5% | 66.0% |
| ProduceForecourtWash | 1 | 63.5% | 51.0% | 66.0% |
| ExteriorDetail | 1 | 64.0% | 68.5% | 67.5% |
| ProduceLotCleanup | 1 | 65.5% | 54.0% | 73.0% |
| SawyerStaffLotCleanup | 1 | 66.0% | 59.5% | 60.5% |
| HarvestLotCleanup | 1 | 66.5% | 56.5% | 58.5% |
| SpaVacuumBayWash | 1 | 66.5% | 65.0% | 57.0% |
| SpaWindows | 1 | 67.0% | 69.5% | 67.5% |
| ProduceStagingSweep | 1 | 68.5% | 57.0% | 73.0% |
| ContractDetail | 1 | 69.0% | 69.0% | 62.5% |
| TownHallPorticoWash | 1 | 71.5% | 60.5% | 66.5% |
| TownHallLawn | 1 | 74.5% | 68.0% | 78.5% |
| TownHallSweep | 1 | 74.5% | 68.0% | 74.5% |
| TownHallForecourtLeaves | 1 | 77.5% | 63.0% | 78.5% |
| DealerDetails | 5 | 99.5% | 99.0% | 99.0% |
| TownHallDocuments | 1 | 100.0% | 67.0% | 100.0% |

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

**18 of 18 pass.**

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job type rings (at least 10 times in each Level 11 1,000-call profile but P8, P9; a family is one job type) | ✅ pass | fewest: 11 (SawyerStoreSweep in P3); in P8, P9: 6 (ProduceStagingSweep in P9); the fewest one job of a shared type: 0 (ServiceDetail in P6) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 69% (P3) to 73% (P1) |
| R3 | Each built Westbridge job type rings in at least 40% of fifty-call sessions (Julie lowered it from 60%, 2026-12-24), and none gets more than 4 calls in 9 of 10 (S1, S4, S5) | ✅ pass | S1: lowest 41.5%, most of one type 3 (90th percentile); S4: lowest 44.5%, most of one type 3 (90th percentile); S5: lowest 47.5%, most of one type 3 (90th percentile); every job type together: 0% (S1), 0% (S4), 0% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 0.9%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 27% (P1); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 70%, P3 69%; Cleaning 48% of P8's calls (67% in P1); Landscaping 50% of P9's (19% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | -1.0 and -0.9 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 32 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Alvarez in P6, Maplewood), in 549 picks; over 1000-call sessions 2.39× (Alvarez in P2, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 5.31× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer with a job of their own calls in 9 of 10 fifty-call sessions, each on their own, and each customer sharing a job type in at least 1 of 3 (S1, S5) | ✅ pass | own job, lowest: S1 Delgado 99.0%, S5 Becker 99.0% (under 9 in 10: S1 none; S5 none); the four lowest: S1 Delgado 99.0%, Becker 99.5%, Dawson 99.5%, Bennett 100.0%; S5 Becker 99.0%, Bennett 100.0%, Dawson 100.0%, Delgado 100.0%; shared type, lowest: S1 Young 33.5%, S5 Jensen 34.0%; for information, sessions in which every own-job customer called (the reading before 2026-12-24): S1 98.0%, S5 99.0% |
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
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 70% | 11.6% | 1.1–14.0% | 2.30× (Collins) | 2 |
| Gameplay's Studio save (the six others met, one job each) | 70% | 11.8% | 1.1–14.0% | 2.21× (Collins) | 2 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 16 | Foster 3.8%, 2.00× | Alvarez 3.8%, 2.00× | Rivera 0.3%, 0.18× |
| Westbridge | 12 | Hayes 10.2%, 1.75× | Becker 10.2%, 1.75× | Turner 1.3%, 0.22× |

