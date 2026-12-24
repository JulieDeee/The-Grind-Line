# Call-selection simulation: rules at 6d54aba

Source: 6d54aba (HEAD 6d54aba). Level 11. Version 6 window on: true. 1000 calls a profile; 2000 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 165. CallService.offersFor gives 87 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **66**: 11 Maplewood, 55 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 55 in 66 = 83%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 63 |
| can ring | 87 |
| job above the player's level | 15 |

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
| Becker (Harvest Foods) | KitchenSupply | 12 | job above the player's level |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallPorticoWash | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | yes |
| Chen (Star Laundry) | CollectionRoute | 12 | job above the player's level |
| Chen (Star Laundry) | GarmentCollection | 12 | job above the player's level |
| Dawson (Westbridge Travel Center) | DieselLaneWashD1 | 11 | yes |
| Dawson (Westbridge Travel Center) | DieselLaneWashD2 | 11 | yes |
| Dawson (Westbridge Travel Center) | ForecourtWash | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterLawn | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterShopSweep | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterWindows | 11 | yes |
| Dawson (Westbridge Travel Center) | TruckParkingCleanupA | 11 | yes |
| Dawson (Westbridge Travel Center) | TruckParkingCleanupB | 11 | yes |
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
| Hayes (Junction Freight & Parcel) | ParcelRound | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | job above the player's level |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Hayes (Junction Freight & Parcel) | WestParcelRound | 11 | yes |
| Jensen (Motor Row Collision & Recovery) | CollectionDetail | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | job above the player's level |
| Moretti (The Copper Spoon) | EventServing | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | job above the player's level |
| Ortiz (Westbridge Produce) | ProduceApronWashNorth | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceApronWashSouth | 11 | yes |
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
| Sawyer (Sawyer Lumber) | SawyerApronWash | 11 | yes |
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
| No bike | 0 | 61 | 5 |
| Bike, nothing fitted | 0 | 61 | 5 |
| Bike and basket | 2 | 62 | 4 |
| Bike, basket and panniers | 4 | 66 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 71% (712 of 1000) | 66 (11 + 55) | 28 (12) | 0% | 2% | 2 | 1 | 5 | 20 |
| P2 | Settled: no bike (no cargo), accepts every call | 69% (693 of 1000) | 61 (9 + 52) | 28 (12) | 1% | 5% | 2 | 1 | 6 | 20 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 71% (710 of 1000) | 61 (9 + 52) | 28 (12) | 0% | 3% | 2 | 1 | 5 | 20 |
| P4 | Settled: bike with the basket only | 71% (711 of 1000) | 62 (10 + 52) | 28 (12) | 0% | 2% | 2 | 1 | 5 | 20 |
| P5 | Settled: standing in Westbridge at the start | 70% (701 of 1000) | 66 (11 + 55) | 27 (12) | 0% | 3% | 2 | 1 | 5 | 20 |
| P6 | Settled: declines every Maplewood call | 70% (699 of 1000) | 66 (11 + 55) | 28 (12) | 1% | 3% | 2 | 1 | 6 | 29 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 69% (690 of 1000) | 66 (11 + 55) | 28 (12) | 0% | 3% | 2 | 1 | 7 | 26 |
| P8 | Settled: on the Cleaning course | 71% (712 of 1000) | 66 (11 + 55) | 28 (12) | 1% | 4% | 2 | 1 | 6 | 19 |
| P9 | Settled: Preferred Work Landscaping | 71% (707 of 1000) | 65 (11 + 54) | 26 (11) | 0% | 2% | 2 | 1 | 5 | 18 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 69% (693 of 1000) | 65 (11 + 54) | 27 (11) | 0% | 2% | 1 | 1 | 8 | 20 |
| P11 | Just reached Level 11, declines every Maplewood call | 72% (715 of 1000) | 66 (11 + 55) | 28 (12) | 0% | 2% | 2 | 1 | 5 | 29 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 72% (720 of 1000) | 66 (11 + 55) | 28 (12) | 0% | 2% | 2 | 1 | 6 | 27 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 71% (707 of 1000) | 75 (6 + 69) | 29 (15) | 1% | 6% | 3 | 1 | 5 | 19 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Dawson 11% | Sawyer 11% | 22% | 3 | 1 |
| P2 | Becker 11% | Ortiz 11% | 22% | 3 | 1 |
| P3 | Becker 11% | Sawyer 11% | 22% | 3 | 1 |
| P4 | Dawson 11% | Sawyer 11% | 23% | 3 | 1 |
| P5 | Becker 11% | Dawson 11% | 22% | 3 | 1 |
| P6 | Becker 12% | Sawyer 11% | 23% | 3 | 1 |
| P7 | Dawson 11% | Becker 11% | 22% | 3 | 1 |
| P8 | Hayes 11% | Becker 10% | 21% | 3 | 1 |
| P9 | Dawson 13% | Bennett 11% | 24% | 3 | 1 |
| P10 | Hayes 11% | Ortiz 11% | 22% | 3 | 1 |
| P11 | Sawyer 12% | Dawson 11% | 23% | 3 | 1 |
| P12 | Hayes 12% | Ortiz 11% | 23% | 3 | 1 |
| P13 | Hayes 10% | Sawyer 9% | 18% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | CollectionDetail | ContractDetail | DieselLaneWashD1 | DieselLaneWashD2 | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | HarvestAisleSweep | HarvestApronWashNorth | HarvestApronWashSouth | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestServiceWash | HarvestStripLeaves | JunctionApronWash | JunctionForecourtLeaves | JunctionOfficeWindows | JunctionRearLaneCleanup | JunctionTruckCourtCleanup | LotDetail | MotorRowParcelRound | ProduceApronWashNorth | ProduceApronWashSouth | ProduceForecourtWash | ProduceLotCleanup | ProduceRackSweep | ProduceStagingSweep | ProduceWindows | SawyerApronWash | SawyerCarParkCleanup | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStaffLotCleanup | SawyerStoreSweep | ServiceDetail | ShowroomDetail | SpaPayLaneWash | SpaVacuumBayWash | SpaWindows | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | TravelCenterLawn | TravelCenterShopSweep | TravelCenterWindows | TruckParkingCleanupA | TruckParkingCleanupB | WarehouseSweep | WestParcelRound | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 5 | 15 | 14 | 14 | 17 | 2 | 15 | 13 | 13 | 14 | 13 | 14 | 13 | 13 | 13 | 14 | 14 | 12 | 13 | 13 | 5 | 13 | 14 | 13 | 13 | 13 | 14 | 13 | 13 | 13 | 14 | 14 | 13 | 13 | 16 | 14 | 4 | 1 | 15 | 14 | 15 | 13 | 16 | 15 | 16 | 16 | 16 | 13 | 14 | 14 | 14 | 14 | 13 | 14 | 13 |
| P2 | 2 | 16 | 13 | 13 | 17 | 2 | 13 | 15 | 14 | 13 | 14 | 14 | 13 | 15 | 14 | 16 | 15 | 16 | 15 | 15 | 2 | 0 | 14 | 14 | 13 | 14 | 13 | 15 | 14 | 13 | 13 | 13 | 14 | 13 | 14 | 12 | 4 | 7 | 16 | 16 | 17 | 15 | 0 | 15 | 16 | 18 | 16 | 14 | 14 | 13 | 14 | 14 | 15 | 0 | 13 |
| P3 | 3 | 18 | 12 | 13 | 17 | 3 | 13 | 13 | 16 | 14 | 13 | 15 | 14 | 14 | 15 | 17 | 18 | 17 | 17 | 18 | 4 | 0 | 13 | 13 | 13 | 14 | 14 | 13 | 13 | 14 | 14 | 15 | 14 | 13 | 13 | 14 | 4 | 3 | 17 | 17 | 17 | 13 | 0 | 19 | 17 | 17 | 16 | 12 | 14 | 12 | 14 | 13 | 17 | 0 | 14 |
| P4 | 2 | 16 | 14 | 15 | 18 | 4 | 13 | 14 | 14 | 13 | 13 | 14 | 14 | 14 | 14 | 15 | 14 | 15 | 15 | 16 | 4 | 0 | 14 | 14 | 14 | 15 | 13 | 14 | 13 | 14 | 15 | 13 | 13 | 15 | 14 | 14 | 2 | 7 | 16 | 18 | 17 | 14 | 0 | 17 | 18 | 18 | 17 | 14 | 15 | 14 | 14 | 14 | 15 | 0 | 15 |
| P5 | 3 | 16 | 13 | 14 | 16 | 5 | 13 | 12 | 13 | 14 | 15 | 15 | 14 | 14 | 14 | 13 | 14 | 14 | 13 | 14 | 2 | 13 | 11 | 13 | 12 | 13 | 12 | 12 | 13 | 12 | 12 | 12 | 11 | 14 | 13 | 13 | 3 | 3 | 17 | 15 | 16 | 13 | 16 | 16 | 16 | 16 | 16 | 12 | 14 | 14 | 14 | 14 | 13 | 13 | 13 |
| P6 | 4 | 16 | 12 | 12 | 16 | 3 | 12 | 13 | 15 | 15 | 15 | 14 | 15 | 14 | 14 | 13 | 13 | 13 | 14 | 13 | 3 | 14 | 12 | 10 | 11 | 12 | 11 | 12 | 13 | 15 | 14 | 14 | 14 | 14 | 13 | 14 | 4 | 3 | 16 | 16 | 16 | 14 | 15 | 16 | 15 | 15 | 16 | 13 | 12 | 12 | 13 | 12 | 12 | 13 | 14 |
| P7 | 4 | 15 | 15 | 14 | 16 | 3 | 13 | 13 | 13 | 12 | 13 | 13 | 14 | 14 | 13 | 15 | 13 | 13 | 12 | 12 | 5 | 13 | 14 | 13 | 12 | 13 | 13 | 13 | 13 | 13 | 12 | 12 | 12 | 12 | 13 | 13 | 2 | 1 | 14 | 15 | 15 | 14 | 15 | 16 | 15 | 16 | 15 | 13 | 14 | 13 | 14 | 15 | 12 | 12 | 13 |
| P8 | 11 | 25 | 9 | 9 | 27 | 6 | 8 | 36 | 9 | 10 | 10 | 10 | 9 | 8 | 36 | 8 | 22 | 8 | 9 | 10 | 9 | 22 | 9 | 8 | 10 | 10 | 9 | 10 | 9 | 9 | 8 | 9 | 9 | 36 | 10 | 9 | 7 | 4 | 9 | 8 | 9 | 9 | 23 | 23 | 23 | 10 | 9 | 38 | 9 | 9 | 9 | 9 | 9 | 20 | 9 |
| P9 | 0 | 10 | 9 | 8 | 11 | 1 | 9 | 40 | 8 | 8 | 8 | 8 | 7 | 8 | 41 | 8 | 40 | 8 | 8 | 8 | 4 | 8 | 7 | 7 | 8 | 8 | 7 | 7 | 9 | 8 | 7 | 7 | 7 | 41 | 8 | 7 | 2 | 2 | 10 | 42 | 9 | 7 | 8 | 40 | 40 | 9 | 9 | 42 | 40 | 9 | 8 | 9 | 7 | 8 | 8 |
| P10 | 0 | 17 | 12 | 13 | 15 | 5 | 13 | 13 | 13 | 12 | 11 | 11 | 11 | 11 | 12 | 15 | 14 | 15 | 14 | 13 | 1 | 14 | 14 | 13 | 15 | 13 | 15 | 14 | 14 | 12 | 12 | 11 | 12 | 12 | 12 | 12 | 5 | 6 | 16 | 15 | 15 | 13 | 18 | 16 | 17 | 16 | 17 | 14 | 13 | 12 | 13 | 13 | 12 | 14 | 12 |
| P11 | 5 | 17 | 13 | 13 | 16 | 2 | 14 | 13 | 13 | 13 | 13 | 12 | 13 | 13 | 13 | 12 | 13 | 13 | 13 | 12 | 3 | 13 | 14 | 14 | 13 | 13 | 15 | 13 | 14 | 16 | 16 | 15 | 13 | 15 | 13 | 14 | 5 | 1 | 16 | 15 | 15 | 12 | 15 | 16 | 16 | 17 | 16 | 15 | 14 | 14 | 13 | 14 | 13 | 14 | 14 |
| P12 | 3 | 15 | 12 | 13 | 15 | 4 | 13 | 14 | 14 | 13 | 13 | 13 | 13 | 13 | 13 | 15 | 14 | 15 | 15 | 16 | 3 | 14 | 13 | 14 | 13 | 16 | 15 | 14 | 14 | 13 | 14 | 14 | 14 | 14 | 12 | 14 | 2 | 4 | 16 | 16 | 16 | 14 | 15 | 16 | 17 | 17 | 17 | 12 | 12 | 12 | 12 | 12 | 14 | 14 | 15 |
| P13 | 3 | 16 | 11 | 10 | 15 | 0 | 10 | 8 | 7 | 9 | 7 | 7 | 7 | 7 | 7 | 10 | 10 | 11 | 10 | 8 | 2 | 10 | 7 | 8 | 7 | 7 | 8 | 9 | 7 | 9 | 10 | 9 | 10 | 9 | 10 | 10 | 5 | 4 | 16 | 15 | 15 | 7 | 15 | 15 | 15 | 15 | 15 | 11 | 10 | 11 | 11 | 10 | 10 | 9 | 11 |

**P1, calls by job:** FencePainting 44, HouseCleaning 43, PressureWashing 43, HomeCleaning 42, HardwareRoute 26, MixedRoute 18, ExteriorDetail 17, GroundsGardening 16, GroundsMowing 16, LeafBlowing 16, SawyerStaffLotCleanup 16, TownHallDocuments 16, TownHallLawn 16, TownHallPorticoWash 16, TownHallSweep 16, ContractDetail 15, ForecourtWash 15, SpaPayLaneWash 15, SpaWindows 15, TownHallForecourtLeaves 15, DieselLaneWashD1 14, DieselLaneWashD2 14, HarvestApronWashNorth 14, HarvestCrossAisleSweep 14, JunctionApronWash 14, JunctionForecourtLeaves 14, ProduceApronWashNorth 14, ProduceRackSweep 14, SawyerCarParkCleanup 14, SawyerCarParkWashNorth 14, SawyerStoreSweep 14, SpaVacuumBayWash 14, TravelCenterShopSweep 14, TravelCenterWindows 14, TruckParkingCleanupA 14, TruckParkingCleanupB 14, WestParcelRound 14, FrontageLeaves 13, HarvestAisleSweep 13, HarvestApronWashSouth 13, HarvestLotCleanup 13, HarvestServiceWash 13, HarvestStripLeaves 13, JunctionRearLaneCleanup 13, JunctionTruckCourtCleanup 13, MotorRowParcelRound 13, ProduceApronWashSouth 13, ProduceForecourtWash 13, ProduceLotCleanup 13, ProduceStagingSweep 13, ProduceWindows 13, SawyerApronWash 13, SawyerCarParkWashSouth 13, SawyerForecourtLeaves 13, StorefrontWindows 13, TravelCenterLawn 13, WarehouseSweep 13, YardCleanup 13, CenterGardening 12, JunctionOfficeWindows 12, WindowCleaning 12, CollectionDetail 5, LotDetail 5, ServiceDetail 4, FleetDetail 2, ShowroomDetail 1.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 71% | 3040 |
| P2 | 1000 | 69% | 2997 |
| P3 | 1000 | 71% | 3023 |
| P4 | 1000 | 71% | 3025 |
| P5 | 1000 | 70% | 3057 |
| P6 | 699 | 100% | 2040 |
| P7 | 722 | 70% | 2350 |
| P8 | 1000 | 71% | 3118 |
| P9 | 1000 | 71% | 3268 |
| P10 | 1000 | 69% | 3049 |
| P11 | 715 | 100% | 2094 |
| P12 | 741 | 97% | 2197 |
| P13 | 1000 | 71% | 3150 |

**P10, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 39 min, Jensen at 39 min, Quinn at 39 min, Turner at 39 min, Young at 39 min.

**P11, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Dawson at 16 min, Delgado at 19 min, Ellis at 29 min, Jensen at 29 min, Quinn at 29 min, Turner at 29 min, Young at 29 min.

**P12, Westbridge introductions:** Bennett at 1 min, Ortiz at 4 min, Sawyer at 7 min, Hayes at 10 min, Becker at 13 min, Delgado at 16 min, Dawson at 27 min, Ellis at 36 min, Jensen at 36 min, Quinn at 36 min, Turner at 36 min, Young at 36 min.

## 3. 2000 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 34.9 (31–39) | 32.2 | 2.7 | 3.1% | 150 |
| S2. Accepts every call, on the Cleaning course | 34.7 (31–39) | 28.9 | 5.8 | 42.0% | 154 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 34.9 (31–39) | 31.4 | 3.4 | 6.8% | 114 |
| S4. Settled save (everyone met), accepts every call | 34.9 (31–39) | 30.8 | 4.2 | 8.8% | 149 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 34.9 (31–39) | 32.1 | 2.8 | 3.5% | 107 |
| S6. Julie's way, every Maplewood call declined | 35.0 (31–39) | 32.3 | 2.7 | 3.7% | 102 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 34.4 (30–39) | 31.3 | 3.1 | 5.0% | 105 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 50 | 0.4% | 45 | 0.0% | 0.0% | 0.0% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 50 | 0.6% | 45 | 0.0% | 0.0% | 0.2% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 50 | 0.5% | 43 | 0.0% | 0.0% | 0.0% |
| S4. Settled save (everyone met), accepts every call | 0.3% | 50 | 0.4% | 50 | 0.0% | 0.0% | 0.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 50 | 0.4% | 42 | 0.0% | 0.0% | 0.0% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 50 | 0.4% | 42 | 0.0% | 0.0% | 0.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.1% | 50 | 0.8% | 41 | 0.0% | 0.0% | 0.0% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 3.6% | 14.2% | 7.3% | 3.0 | 1 | 33 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 0.0% | 0.1% | 13.3% | 9.8% | 2.9 | 1 | 31 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 1.2% | 14.2% | 7.5% | 3.0 | 1 | 33 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 0.0% | 0.7% | 14.5% | 7.4% | 3.0 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 4.2% | 14.2% | 7.4% | 3.0 | 1 | 32 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 0.0% | 4.6% | 14.2% | 7.3% | 3.0 | 1 | 32 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 2.9% | 14.6% | 7.6% | 3.0 | 1 | 33 (100.0%) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (51 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 51 | DieselLaneWashD2 50.4% | ForecourtWash 50.7% | 35 / 42 / 50 | 2; 2; 3 | 100.0% | 98.6% | 5: Turner 18.5% – Young 21.6% |
| S2. Accepts every call, on the Cleaning course | 51 | HarvestServiceWash 37.3% | DieselLaneWashD1 38.0% | 38 / 38 / 41 | 3; 4; 6 | 88.2% | 99.1% | 5: Turner 43.1% – Jensen 45.1% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 51 | ForecourtWash 45.8% | DieselLaneWashD2 47.1% | 35 / 43 / 50 | 2; 2; 3 | 100.0% | 98.8% | 5: Jensen 17.3% – Quinn 21.5% |
| S4. Settled save (everyone met), accepts every call | 51 | HarvestApronWashSouth 52.6% | DieselLaneWashD1 53.8% | 40 / 44 / 51 | 2; 3; 4 | 99.9% | 98.7% | 5: Ellis 18.0% – Young 20.5% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 51 | DieselLaneWashD2 49.6% | DieselLaneWashD1 49.6% | 35 / 42 / 49 | 2; 2; 3 | 100.0% | 98.9% | 5: Young 18.6% – Ellis 20.3% |
| S6. Julie's way, every Maplewood call declined | 51 | ForecourtWash 49.7% | DieselLaneWashD1 50.2% | 32 / 43 / 48 | 2; 2; 3 | 100.0% | 99.2% | 5: Turner 17.9% – Young 19.9% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 48 | DieselLaneWashD1 50.0% | DieselLaneWashD2 51.1% | 29 / 38 / 43 | 2; 2; 3 | 100.0% | 98.6% | 5: Young 23.4% – Turner 24.6% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| DieselLaneWashD2 | 1 | 50.4% | 55.0% | 49.6% |
| ForecourtWash | 1 | 50.7% | 53.8% | 49.6% |
| DieselLaneWashD1 | 1 | 51.4% | 53.8% | 49.6% |
| HarvestServiceWash | 1 | 53.1% | 56.6% | 54.5% |
| TravelCenterShopSweep | 1 | 53.2% | 59.0% | 52.3% |
| TruckParkingCleanupB | 1 | 53.6% | 58.2% | 52.9% |
| TruckParkingCleanupA | 1 | 54.0% | 57.2% | 51.5% |
| TravelCenterWindows | 1 | 54.1% | 59.6% | 54.8% |
| HarvestApronWashSouth | 1 | 54.3% | 52.6% | 54.4% |
| TravelCenterLawn | 1 | 55.4% | 60.7% | 53.4% |
| JunctionApronWash | 1 | 56.0% | 54.6% | 57.2% |
| HarvestApronWashNorth | 1 | 56.2% | 54.8% | 54.0% |
| HarvestLotCleanup | 1 | 56.4% | 58.2% | 57.6% |
| StorefrontWindows | 1 | 56.8% | 58.6% | 57.4% |
| HarvestCrossAisleSweep | 1 | 57.5% | 57.7% | 57.8% |
| JunctionOfficeWindows | 1 | 58.5% | 56.3% | 57.8% |
| HarvestStripLeaves | 1 | 58.7% | 59.9% | 56.0% |
| SawyerApronWash | 1 | 58.8% | 54.1% | 60.9% |
| JunctionForecourtLeaves | 1 | 58.8% | 59.1% | 61.5% |
| WarehouseSweep | 1 | 58.9% | 57.0% | 59.8% |
| SawyerCarParkWashNorth | 1 | 59.1% | 55.1% | 60.1% |
| HarvestAisleSweep | 1 | 59.4% | 59.2% | 57.0% |
| JunctionTruckCourtCleanup | 1 | 59.5% | 57.0% | 59.9% |
| JunctionRearLaneCleanup | 1 | 59.7% | 57.2% | 59.6% |
| SawyerCarParkWashSouth | 1 | 60.1% | 55.9% | 60.5% |
| YardCleanup | 1 | 60.1% | 57.8% | 63.9% |
| WestParcelRound | 1 | 60.7% | 56.5% | 60.2% |
| MotorRowParcelRound | 1 | 61.0% | 58.3% | 60.1% |
| ProduceApronWashNorth | 1 | 62.3% | 55.3% | 63.4% |
| ProduceForecourtWash | 1 | 62.8% | 54.0% | 61.2% |
| SawyerStoreSweep | 1 | 62.9% | 60.1% | 64.2% |
| SawyerCarParkCleanup | 1 | 63.0% | 58.8% | 63.8% |
| SawyerStaffLotCleanup | 1 | 63.5% | 56.9% | 63.9% |
| ProduceApronWashSouth | 1 | 64.3% | 54.5% | 62.7% |
| SawyerForecourtLeaves | 1 | 64.6% | 57.9% | 63.5% |
| ProduceStagingSweep | 1 | 65.2% | 57.9% | 66.2% |
| ProduceLotCleanup | 1 | 66.0% | 56.5% | 66.2% |
| ProduceWindows | 1 | 66.2% | 58.0% | 68.4% |
| FrontageLeaves | 1 | 66.6% | 56.4% | 67.2% |
| ProduceRackSweep | 1 | 66.8% | 56.7% | 66.5% |
| SpaPayLaneWash | 1 | 67.5% | 67.0% | 65.3% |
| SpaVacuumBayWash | 1 | 67.8% | 67.8% | 66.0% |
| SpaWindows | 1 | 71.8% | 71.2% | 70.9% |
| TownHallPorticoWash | 1 | 72.5% | 66.3% | 75.0% |
| ExteriorDetail | 1 | 73.2% | 71.7% | 70.7% |
| ContractDetail | 1 | 74.9% | 73.4% | 70.9% |
| TownHallSweep | 1 | 75.8% | 71.2% | 78.8% |
| TownHallForecourtLeaves | 1 | 77.1% | 72.9% | 80.5% |
| TownHallLawn | 1 | 78.2% | 69.0% | 78.0% |
| DealerDetails | 5 | 78.9% | 78.7% | 77.2% |
| TownHallDocuments | 1 | 100.0% | 70.8% | 100.0% |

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
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 96.4% | 100.0% | – | – | 1.2% | – |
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

**16 of 18 pass.**

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job type rings (at least 10 times in each Level 11 1,000-call profile but P8, P9; a family is one job type) | ✅ pass | fewest: 10 (ProduceApronWashSouth in P6); in P8, P9: 7 (ProduceStagingSweep in P9); the fewest one job of a shared type: 0 (CollectionDetail in P9) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 69% (P7) to 72% (P12) |
| R3 | Each built Westbridge job type rings in at least 60% of fifty-call sessions, and none gets more than 4 calls in 9 of 10 (S1, S4, S5) | ❌ fail | S1: lowest 50.4%, most of one type 2 (90th percentile); S4: lowest 52.6%, most of one type 3 (90th percentile); S5: lowest 49.6%, most of one type 2 (90th percentile); every job type together: 0% (S1), 0% (S4), 0% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 1.0%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 28% (P12); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 69%, P3 71%; Cleaning 48% of P8's calls (66% in P1); Landscaping 50% of P9's (18% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | -0.1 and +1.3 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 33 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Dawson in P13, Westbridge), in 549 picks; over 1000-call sessions 2.55× (Alvarez in P2, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 4.81× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer with a job of their own calls in 9 of 10 fifty-call sessions, and each customer sharing a job type in at least 1 of 3 (S1, S5) | ❌ fail | own job: S1 98.6%, S5 98.9%; shared type, lowest: S1 18.5%, S5 18.6%; everyone together: S1 0%, S5 0% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ✅ pass | FC-A 100%, FC-E 100%, FC-F 100% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ✅ pass | FC-B 100%; FC-C 100%; FC-H 100%; FC-I 100%; after a second decline, as the third call again in 0% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ✅ pass | FC-E 100%, FC-F 100% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 1% of runs |

## 6. A save like Julie's, every call declined (20000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 70% | 11.5% | 1.1–14.1% | 2.25× (Collins) | 2 |
| Gameplay's Studio save (the six others met, one job each) | 70% | 11.6% | 1.1–14.0% | 2.27× (Collins) | 2 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 16 | Foster 3.8%, 2.00× | Alvarez 3.8%, 2.00× | Rivera 0.3%, 0.18× |
| Westbridge | 12 | Becker 11.0%, 1.88× | Dawson 11.0%, 1.88× | Young 0.3%, 0.05× |

