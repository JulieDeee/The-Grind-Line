# Call-selection simulation: rules at 100a938

Source: 100a938 (HEAD 100a938). Level 12. Version 6 window on: true. 1000 calls a profile; 2000 sessions of 50 calls.

## 1. What can ring at Level 12 (a settled save, everyone free)

Customer jobs in Config/NPCs: 165. CallService.offersFor gives 82 offers; QA's reasons below agree with it: yes.

Different jobs that can ring: **64**: 6 Maplewood, 58 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 58 in 64 = 91%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 71 |
| can ring | 82 |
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
| Becker (Harvest Foods) | KitchenSupply | 12 | yes |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallPorticoWash | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | yes |
| Chen (Star Laundry) | CollectionRoute | 12 | yes |
| Chen (Star Laundry) | GarmentCollection | 12 | yes |
| Dawson (Westbridge Travel Center) | DieselLaneWashD1 | 11 | retired at this level (the 60-jobs ladder) |
| Dawson (Westbridge Travel Center) | DieselLaneWashD2 | 11 | retired at this level (the 60-jobs ladder) |
| Dawson (Westbridge Travel Center) | ForecourtWash | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterLawn | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterShopSweep | 11 | yes |
| Dawson (Westbridge Travel Center) | TravelCenterWindows | 11 | yes |
| Dawson (Westbridge Travel Center) | TruckParkingCleanupA | 11 | yes |
| Dawson (Westbridge Travel Center) | TruckParkingCleanupB | 11 | retired at this level (the 60-jobs ladder) |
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
| Hayes (Junction Freight & Parcel) | ParcelRound | 12 | yes |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | yes |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Hayes (Junction Freight & Parcel) | WestParcelRound | 11 | yes |
| Jensen (Motor Row Collision & Recovery) | CollectionDetail | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | yes |
| Moretti (The Copper Spoon) | EventServing | 12 | yes |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | yes |
| Ortiz (Westbridge Produce) | ProduceApronWashNorth | 11 | retired at this level (the 60-jobs ladder) |
| Ortiz (Westbridge Produce) | ProduceApronWashSouth | 11 | retired at this level (the 60-jobs ladder) |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceLotCleanup | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRound | 12 | yes |
| Ortiz (Westbridge Produce) | ProduceStagingSweep | 11 | retired at this level (the 60-jobs ladder) |
| Ortiz (Westbridge Produce) | ProduceWindows | 11 | yes |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | yes |
| Parker (Lakeside Event Rentals) | EventTearDown | 12 | yes |
| Quinn (Premier Automotive) | ShowroomDetail | 11 | yes |
| Sawyer (Sawyer Lumber) | HartwellRestock | 12 | yes |
| Sawyer (Sawyer Lumber) | SawyerApronWash | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkCleanup | 11 | retired at this level (the 60-jobs ladder) |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashNorth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashSouth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStaffLotCleanup | 11 | retired at this level (the 60-jobs ladder) |
| Sawyer (Sawyer Lumber) | SawyerStoreSweep | 11 | yes |
| Sawyer (Sawyer Lumber) | YardCleanup | 11 | yes |
| Turner (Westbridge Commercial Motors) | FleetDetail | 11 | yes |
| Vasquez (Brightwater Linen) | LinenDelivery | 12 | yes |
| Vasquez (Brightwater Linen) | LinenRound | 12 | yes |
| Young (Economy Motors) | LotDetail | 11 | yes |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 56 | 8 |
| Bike, nothing fitted | 0 | 56 | 8 |
| Bike and basket | 2 | 56 | 8 |
| Bike, basket and panniers | 4 | 64 | 0 |

## 2. 1000 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 12: bike with basket and panniers, accepts every call | 70% (700 of 1000) | 64 (6 + 58) | 30 (16) | 1% | 6% | 3 | 1 | 6 | 19 |
| P2 | Settled: no bike (no cargo), accepts every call | 69% (689 of 1000) | 56 (5 + 51) | 30 (16) | 1% | 7% | 3 | 1 | 7 | 19 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 70% (700 of 1000) | 56 (5 + 51) | 30 (16) | 1% | 7% | 2 | 1 | 4 | 19 |
| P4 | Settled: bike with the basket only | 72% (721 of 1000) | 56 (5 + 51) | 30 (16) | 1% | 6% | 2 | 1 | 4 | 18 |
| P5 | Settled: standing in Westbridge at the start | 73% (732 of 1000) | 64 (6 + 58) | 30 (16) | 0% | 3% | 2 | 1 | 4 | 19 |
| P6 | Settled: declines every Maplewood call | 70% (695 of 1000) | 64 (6 + 58) | 30 (16) | 0% | 5% | 2 | 1 | 6 | 29 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 68% (681 of 1000) | 63 (6 + 57) | 29 (15) | 0% | 5% | 2 | 1 | 5 | 24 |
| P8 | Settled: on the Cleaning course | 72% (724 of 1000) | 64 (6 + 58) | 30 (16) | 1% | 7% | 3 | 1 | 5 | 19 |
| P9 | Settled: Preferred Work Landscaping | 72% (723 of 1000) | 64 (6 + 58) | 30 (16) | 0% | 6% | 3 | 1 | 4 | 18 |
| P10 | Just reached Level 12 (Westbridge's introductions start now), accepts every call | 70% (702 of 1000) | 64 (6 + 58) | 30 (16) | 1% | 5% | 2 | 1 | 3 | 19 |
| P11 | Just reached Level 12, declines every Maplewood call | 69% (686 of 1000) | 64 (6 + 58) | 30 (16) | 1% | 4% | 2 | 1 | 5 | 29 |
| P12 | Just reached Level 12, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 71% (714 of 1000) | 64 (6 + 58) | 30 (16) | 1% | 4% | 2 | 1 | 6 | 27 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 69% (694 of 1000) | 64 (6 + 58) | 30 (16) | 1% | 5% | 2 | 1 | 6 | 19 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Sawyer 8% | Dawson 8% | 17% | 3 | 1 |
| P2 | Ortiz 9% | Dawson 9% | 18% | 3 | 1 |
| P3 | Dawson 9% | Becker 8% | 17% | 3 | 1 |
| P4 | Ortiz 9% | Sawyer 9% | 18% | 3 | 1 |
| P5 | Becker 10% | Bennett 9% | 19% | 3 | 1 |
| P6 | Sawyer 9% | Bennett 8% | 17% | 3 | 1 |
| P7 | Dawson 8% | Ortiz 8% | 16% | 3 | 1 |
| P8 | Sawyer 10% | Becker 9% | 20% | 3 | 1 |
| P9 | Bennett 11% | Dawson 11% | 23% | 3 | 1 |
| P10 | Becker 10% | Sawyer 8% | 18% | 3 | 1 |
| P11 | Ortiz 9% | Becker 8% | 18% | 3 | 1 |
| P12 | Ortiz 10% | Becker 9% | 19% | 3 | 1 |
| P13 | Becker 9% | Hayes 9% | 18% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | CateringDrop | CollectionDetail | CollectionRoute | ContractDetail | DryGoodsRun | EventServing | EventSetup | EventTearDown | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | GarmentCollection | HartwellRestock | HarvestApronWashNorth | HarvestApronWashSouth | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestStripLeaves | JunctionApronWash | JunctionForecourtLeaves | JunctionOfficeWindows | JunctionTruckCourtCleanup | KitchenSupply | LinenDelivery | LinenRound | LotDetail | MarketRestock | MotorRowParcelRound | ParcelRound | ProduceForecourtWash | ProduceLotCleanup | ProduceRackSweep | ProduceRound | ProduceWindows | SawyerApronWash | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStoreSweep | ServiceDetail | ShopParcels | ShowroomDetail | SpaVacuumBayWash | SpaWindows | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | TravelCenterLawn | TravelCenterShopSweep | TravelCenterWindows | TruckParkingCleanupA | WarehouseSweep | WestParcelRound | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 16 | 3 | 16 | 19 | 9 | 18 | 18 | 17 | 19 | 4 | 16 | 12 | 16 | 11 | 10 | 9 | 10 | 10 | 9 | 10 | 10 | 9 | 10 | 8 | 16 | 17 | 5 | 9 | 8 | 7 | 10 | 10 | 11 | 9 | 9 | 12 | 11 | 13 | 13 | 13 | 3 | 9 | 5 | 18 | 17 | 9 | 14 | 17 | 17 | 17 | 17 | 16 | 17 | 17 | 17 | 9 | 7 | 12 |
| P2 | 18 | 6 | 0 | 18 | 8 | 17 | 18 | 17 | 18 | 4 | 17 | 16 | 18 | 13 | 9 | 8 | 10 | 9 | 9 | 14 | 14 | 14 | 13 | 8 | 18 | 0 | 3 | 16 | 0 | 0 | 14 | 15 | 15 | 0 | 15 | 13 | 11 | 13 | 11 | 12 | 2 | 15 | 6 | 18 | 19 | 9 | 0 | 18 | 18 | 18 | 18 | 18 | 17 | 18 | 17 | 13 | 0 | 13 |
| P3 | 20 | 7 | 0 | 21 | 12 | 20 | 19 | 20 | 20 | 1 | 17 | 13 | 22 | 11 | 9 | 11 | 10 | 10 | 10 | 12 | 13 | 13 | 13 | 11 | 20 | 0 | 5 | 13 | 0 | 0 | 12 | 14 | 12 | 0 | 13 | 10 | 10 | 12 | 10 | 10 | 4 | 13 | 3 | 20 | 19 | 10 | 0 | 20 | 19 | 20 | 20 | 18 | 18 | 18 | 18 | 13 | 0 | 11 |
| P4 | 19 | 5 | 0 | 20 | 9 | 20 | 20 | 19 | 19 | 2 | 16 | 15 | 20 | 13 | 10 | 9 | 10 | 10 | 10 | 14 | 15 | 15 | 14 | 10 | 21 | 0 | 5 | 15 | 0 | 0 | 16 | 15 | 15 | 0 | 15 | 13 | 13 | 12 | 12 | 13 | 4 | 15 | 6 | 19 | 20 | 9 | 0 | 20 | 19 | 19 | 19 | 17 | 15 | 16 | 16 | 15 | 0 | 13 |
| P5 | 17 | 2 | 17 | 17 | 12 | 18 | 18 | 18 | 16 | 4 | 16 | 11 | 18 | 11 | 13 | 12 | 14 | 13 | 13 | 8 | 9 | 9 | 9 | 13 | 18 | 18 | 3 | 10 | 10 | 10 | 11 | 10 | 11 | 10 | 11 | 11 | 12 | 12 | 11 | 12 | 5 | 9 | 6 | 17 | 17 | 12 | 17 | 18 | 17 | 17 | 17 | 15 | 15 | 16 | 17 | 8 | 9 | 12 |
| P6 | 17 | 4 | 17 | 18 | 9 | 17 | 17 | 17 | 17 | 4 | 16 | 10 | 17 | 13 | 8 | 11 | 7 | 8 | 8 | 10 | 9 | 9 | 10 | 9 | 17 | 17 | 3 | 10 | 8 | 10 | 9 | 11 | 10 | 10 | 10 | 12 | 12 | 12 | 13 | 13 | 3 | 8 | 5 | 17 | 17 | 9 | 16 | 17 | 17 | 16 | 16 | 16 | 16 | 16 | 17 | 9 | 9 | 12 |
| P7 | 15 | 0 | 17 | 16 | 9 | 17 | 16 | 17 | 16 | 3 | 16 | 11 | 17 | 10 | 10 | 10 | 10 | 10 | 10 | 8 | 8 | 9 | 7 | 10 | 16 | 17 | 4 | 11 | 7 | 9 | 11 | 11 | 12 | 12 | 13 | 12 | 11 | 11 | 10 | 11 | 4 | 9 | 8 | 16 | 17 | 10 | 15 | 15 | 15 | 15 | 14 | 16 | 17 | 16 | 16 | 9 | 8 | 11 |
| P8 | 15 | 7 | 15 | 22 | 8 | 25 | 22 | 22 | 21 | 3 | 12 | 13 | 15 | 15 | 13 | 13 | 13 | 12 | 16 | 13 | 13 | 12 | 11 | 7 | 10 | 10 | 4 | 5 | 5 | 5 | 14 | 15 | 12 | 5 | 13 | 12 | 12 | 12 | 26 | 13 | 6 | 4 | 10 | 14 | 14 | 12 | 6 | 15 | 13 | 13 | 13 | 26 | 12 | 14 | 12 | 13 | 4 | 12 |
| P9 | 10 | 2 | 8 | 11 | 4 | 12 | 10 | 11 | 11 | 2 | 10 | 42 | 10 | 6 | 5 | 5 | 5 | 6 | 42 | 6 | 42 | 6 | 7 | 5 | 10 | 10 | 4 | 6 | 4 | 4 | 8 | 8 | 7 | 6 | 8 | 7 | 7 | 6 | 42 | 7 | 4 | 4 | 1 | 42 | 11 | 5 | 9 | 42 | 42 | 10 | 11 | 41 | 41 | 11 | 10 | 5 | 4 | 8 |
| P10 | 18 | 3 | 18 | 16 | 12 | 18 | 17 | 17 | 18 | 9 | 17 | 10 | 18 | 13 | 12 | 11 | 11 | 14 | 13 | 10 | 9 | 8 | 9 | 12 | 17 | 17 | 4 | 11 | 10 | 8 | 9 | 10 | 8 | 10 | 9 | 12 | 12 | 12 | 10 | 12 | 3 | 8 | 2 | 17 | 17 | 12 | 12 | 15 | 14 | 13 | 12 | 16 | 15 | 16 | 16 | 9 | 9 | 12 |
| P11 | 15 | 3 | 17 | 16 | 10 | 16 | 17 | 16 | 16 | 1 | 15 | 13 | 16 | 9 | 10 | 11 | 11 | 12 | 9 | 9 | 8 | 9 | 9 | 10 | 16 | 16 | 1 | 13 | 9 | 9 | 13 | 13 | 15 | 13 | 13 | 11 | 9 | 9 | 10 | 10 | 9 | 9 | 4 | 18 | 15 | 10 | 14 | 15 | 14 | 16 | 16 | 15 | 15 | 15 | 15 | 9 | 9 | 10 |
| P12 | 16 | 6 | 16 | 17 | 10 | 18 | 17 | 17 | 18 | 2 | 13 | 14 | 14 | 11 | 11 | 11 | 13 | 13 | 11 | 8 | 11 | 9 | 9 | 10 | 16 | 16 | 1 | 13 | 7 | 8 | 14 | 16 | 14 | 12 | 14 | 10 | 12 | 10 | 11 | 10 | 3 | 7 | 8 | 18 | 19 | 12 | 16 | 18 | 17 | 17 | 18 | 13 | 14 | 14 | 14 | 8 | 7 | 12 |
| P13 | 15 | 6 | 16 | 17 | 11 | 16 | 16 | 16 | 17 | 3 | 16 | 9 | 15 | 12 | 11 | 11 | 12 | 11 | 12 | 9 | 10 | 10 | 11 | 12 | 16 | 16 | 4 | 10 | 11 | 9 | 9 | 10 | 9 | 10 | 9 | 12 | 12 | 12 | 13 | 12 | 4 | 9 | 2 | 16 | 16 | 12 | 14 | 14 | 15 | 14 | 14 | 16 | 15 | 16 | 16 | 10 | 10 | 13 |

**P1, calls by job:** PressureWashing 61, FencePainting 60, HomeCleaning 58, MixedRoute 43, GroundsMowing 41, CenterGardening 37, ContractDetail 19, ExteriorDetail 19, EventServing 18, EventSetup 18, SpaVacuumBayWash 18, EventTearDown 17, LinenRound 17, SpaWindows 17, TownHallForecourtLeaves 17, TownHallLawn 17, TownHallPorticoWash 17, TownHallSweep 17, TravelCenterShopSweep 17, TravelCenterWindows 17, TruckParkingCleanupA 17, CateringDrop 16, CollectionRoute 16, ForecourtWash 16, GarmentCollection 16, LinenDelivery 16, TravelCenterLawn 16, TownHallDocuments 14, SawyerCarParkWashSouth 13, SawyerForecourtLeaves 13, SawyerStoreSweep 13, FrontageLeaves 12, SawyerApronWash 12, YardCleanup 12, HartwellRestock 11, ProduceRackSweep 11, SawyerCarParkWashNorth 11, HarvestApronWashNorth 10, HarvestCrossAisleSweep 10, HarvestLotCleanup 10, JunctionApronWash 10, JunctionForecourtLeaves 10, JunctionTruckCourtCleanup 10, ProduceForecourtWash 10, ProduceLotCleanup 10, DryGoodsRun 9, HarvestApronWashSouth 9, HarvestStripLeaves 9, JunctionOfficeWindows 9, MarketRestock 9, ProduceRound 9, ProduceWindows 9, ShopParcels 9, StorefrontWindows 9, WarehouseSweep 9, KitchenSupply 8, MotorRowParcelRound 8, ParcelRound 7, WestParcelRound 7, LotDetail 5, ShowroomDetail 5, FleetDetail 4, CollectionDetail 3, ServiceDetail 3.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 1000 | 70% | 3191 |
| P2 | 1000 | 69% | 3234 |
| P3 | 1000 | 70% | 3193 |
| P4 | 1000 | 72% | 3257 |
| P5 | 1000 | 73% | 3195 |
| P6 | 695 | 100% | 2073 |
| P7 | 722 | 67% | 2500 |
| P8 | 1000 | 72% | 3228 |
| P9 | 1000 | 72% | 3415 |
| P10 | 1000 | 70% | 3214 |
| P11 | 686 | 100% | 2056 |
| P12 | 736 | 97% | 2213 |
| P13 | 1000 | 69% | 3216 |

**P10, Westbridge introductions:** Chen at 0 min, Parker at 3 min, Vasquez at 9 min, Moretti at 23 min.

**P11, Westbridge introductions:** Chen at 1 min, Parker at 4 min, Vasquez at 21 min, Moretti at 24 min.

**P12, Westbridge introductions:** Chen at 0 min, Parker at 3 min, Vasquez at 20 min, Moretti at 23 min.

## 3. 2000 sessions of 50 calls, like Julie's

An existing player who has just reached Level 12: every Maplewood customer and every Level 11 Westbridge customer known, their jobs done, Level 12's introductions starting now; the bike with basket and panniers. (Below, "Julie's session" is her Level 11 report.)

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 35.0 (31–39) | 31.3 | 3.7 | 6.7% | 156 |
| S2. Accepts every call, on the Cleaning course | 35.0 (31–39) | 30.7 | 4.3 | 11.1% | 157 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 35.0 (31–39) | 31.1 | 3.8 | 8.3% | 118 |
| S4. Settled save (everyone met), accepts every call | 35.1 (31–39) | 31.1 | 4.0 | 8.8% | 156 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 35.1 (31–39) | 31.4 | 3.7 | 6.5% | 109 |
| S6. Julie's way, every Maplewood call declined | 35.1 (31–39) | 31.5 | 3.6 | 6.2% | 103 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 34.9 (31–39) | 30.8 | 4.1 | 8.8% | 108 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 1.1% | 0 | 1.8% | 0 | 0.0% | 0.0% | 0.0% |
| S2. Accepts every call, on the Cleaning course | 1.3% | 0 | 1.5% | 0 | 0.1% | 0.0% | 0.1% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 1.7% | 0 | 1.8% | 0 | 0.0% | 0.0% | 0.0% |
| S4. Settled save (everyone met), accepts every call | 1.4% | 50 | 1.7% | 50 | 0.0% | 0.0% | 0.1% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 1.2% | 0 | 1.6% | 0 | 0.0% | 0.0% | 0.0% |
| S6. Julie's way, every Maplewood call declined | 1.5% | 0 | 2.4% | 0 | 0.1% | 0.0% | 0.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 3.0% | 0 | 2.5% | 0 | 0.1% | 0.0% | 0.0% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 0.8% | 12.0% | 7.8% | 2.8 | 1 | 23 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 0.0% | 0.1% | 11.9% | 8.4% | 2.8 | 1 | 23 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 0.4% | 11.9% | 7.8% | 2.8 | 1 | 23 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 0.0% | 0.2% | 12.2% | 7.8% | 2.8 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 0.7% | 12.0% | 7.8% | 2.8 | 0 | 22 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 0.0% | 0.7% | 11.9% | 7.7% | 2.8 | 0 | 22 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 0.2% | 12.1% | 7.9% | 2.8 | 0 | 22 (100.0%) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (54 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 54 | MotorRowParcelRound 30.5% | WestParcelRound 30.8% | 45 / 45 / 50 | 2; 3; 4 | 98.2% | 73.0% | 5: Ellis 34.5% – Young 36.9% |
| S2. Accepts every call, on the Cleaning course | 54 | WestParcelRound 16.8% | MotorRowParcelRound 17.5% | 43 / 48 / 51 | 2; 3; 5 | 92.8% | 43.9% | 5: Quinn 39.2% – Young 41.1% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 54 | WestParcelRound 31.2% | MotorRowParcelRound 33.1% | 45 / 47 / 50 | 2; 3; 5 | 98.5% | 72.6% | 5: Ellis 33.8% – Turner 37.6% |
| S4. Settled save (everyone met), accepts every call | 54 | ShopParcels 39.5% | MotorRowParcelRound 40.2% | 42 / 50 / 53 | 2; 3; 5 | 97.3% | 61.7% | 5: Jensen 37.0% – Ellis 39.4% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 54 | MotorRowParcelRound 31.0% | WestParcelRound 31.3% | 45 / 45 / 50 | 2; 3; 5 | 98.0% | 73.7% | 5: Ellis 35.1% – Jensen 37.7% |
| S6. Julie's way, every Maplewood call declined | 54 | WestParcelRound 32.2% | MotorRowParcelRound 32.6% | 45 / 45 / 50 | 2; 3; 5 | 97.7% | 73.6% | 5: Quinn 35.8% – Jensen 37.2% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 51 | WestParcelRound 30.8% | MotorRowParcelRound 32.9% | 36 / 40 / 45 | 2; 3; 5 | 96.7% | 74.2% | 5: Ellis 36.3% – Jensen 40.1% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| MotorRowParcelRound | 1 | 30.5% | 40.2% | 31.0% |
| WestParcelRound | 1 | 30.8% | 40.5% | 31.3% |
| JunctionApronWash | 1 | 40.9% | 43.5% | 41.4% |
| HarvestApronWashNorth | 1 | 42.8% | 47.9% | 43.9% |
| JunctionForecourtLeaves | 1 | 43.1% | 43.8% | 40.8% |
| WarehouseSweep | 1 | 43.1% | 44.6% | 42.7% |
| HarvestCrossAisleSweep | 1 | 43.2% | 49.2% | 44.4% |
| JunctionTruckCourtCleanup | 1 | 43.6% | 45.6% | 42.7% |
| HarvestApronWashSouth | 1 | 44.0% | 45.0% | 43.2% |
| JunctionOfficeWindows | 1 | 44.2% | 45.2% | 43.9% |
| StorefrontWindows | 1 | 45.3% | 50.1% | 45.3% |
| TownHallDocuments | 1 | 46.2% | 56.2% | 47.6% |
| HarvestLotCleanup | 1 | 46.5% | 48.9% | 44.2% |
| HarvestStripLeaves | 1 | 46.7% | 47.9% | 45.9% |
| ProduceForecourtWash | 1 | 47.0% | 50.9% | 48.7% |
| ProduceLotCleanup | 1 | 48.0% | 53.4% | 51.6% |
| ProduceRackSweep | 1 | 48.4% | 52.8% | 48.6% |
| SawyerCarParkWashNorth | 1 | 48.7% | 49.5% | 47.9% |
| SawyerApronWash | 1 | 49.1% | 50.7% | 50.7% |
| ProduceWindows | 1 | 49.4% | 52.5% | 49.6% |
| FrontageLeaves | 1 | 49.5% | 55.3% | 51.8% |
| SawyerCarParkWashSouth | 1 | 50.4% | 48.6% | 49.5% |
| YardCleanup | 1 | 50.6% | 51.0% | 51.2% |
| SawyerForecourtLeaves | 1 | 50.7% | 54.4% | 50.4% |
| SawyerStoreSweep | 1 | 52.4% | 53.2% | 52.3% |
| ShopParcels | 1 | 53.4% | 39.5% | 54.9% |
| KitchenSupply | 1 | 53.6% | 41.5% | 56.1% |
| ParcelRound | 1 | 54.1% | 40.9% | 53.4% |
| DryGoodsRun | 1 | 55.9% | 45.2% | 56.1% |
| ForecourtWash | 1 | 57.2% | 60.2% | 58.3% |
| TownHallPorticoWash | 1 | 58.8% | 59.2% | 58.0% |
| TownHallForecourtLeaves | 1 | 59.5% | 64.1% | 59.8% |
| TravelCenterWindows | 1 | 59.6% | 62.7% | 59.8% |
| TownHallSweep | 1 | 60.4% | 65.8% | 60.4% |
| TravelCenterLawn | 1 | 60.4% | 63.0% | 58.9% |
| TruckParkingCleanupA | 1 | 60.4% | 62.8% | 61.9% |
| TravelCenterShopSweep | 1 | 60.6% | 62.5% | 59.6% |
| ProduceRound | 1 | 60.6% | 48.0% | 61.2% |
| SpaVacuumBayWash | 1 | 60.7% | 64.1% | 61.4% |
| TownHallLawn | 1 | 60.8% | 62.8% | 62.6% |
| MarketRestock | 1 | 61.1% | 50.4% | 59.2% |
| HartwellRestock | 1 | 61.5% | 49.3% | 62.6% |
| ContractDetail | 1 | 63.4% | 68.3% | 64.3% |
| ExteriorDetail | 1 | 63.9% | 64.6% | 63.6% |
| SpaWindows | 1 | 64.8% | 67.3% | 62.8% |
| CateringDrop | 1 | 71.2% | 65.8% | 70.6% |
| LinenDelivery | 1 | 72.2% | 66.9% | 72.7% |
| LinenRound | 1 | 72.2% | 68.5% | 70.7% |
| CollectionRoute | 1 | 75.5% | 66.0% | 77.1% |
| GarmentCollection | 1 | 76.8% | 67.0% | 77.6% |
| EventServing | 1 | 84.7% | 71.8% | 84.2% |
| EventTearDown | 1 | 86.2% | 71.3% | 88.2% |
| EventSetup | 1 | 87.1% | 73.8% | 86.2% |
| DealerDetails | 5 | 99.0% | 99.4% | 99.4% |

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
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 96.0% | 100.0% | – | – | 1.2% | – |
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
| R1 | Every built Westbridge job type rings (at least 10 times in each Level 12 1,000-call profile but P8, P9; a family is one job type) | ❌ fail | fewest: 7 (WestParcelRound in P1); in P8, P9: 4 (WestParcelRound in P8); the fewest one job of a shared type: 0 (CollectionDetail in P7) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ✅ pass | 68% (P7) to 73% (P5) |
| R3 | Each built Westbridge job type rings in at least 1 in 3 of fifty-call sessions (Julie lowered it from 60%, 2026-12-24), and none gets more than 4 calls in 9 of 10 (S1, S4, S5) | ❌ fail | S1: lowest 30.5%, most of one type 3 (90th percentile); S4: lowest 39.5%, most of one type 3 (90th percentile); S5: lowest 31.0%, most of one type 3 (90th percentile); every job type together: 0% (S1), 0% (S4), 0% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ✅ pass | same job at most 1.4%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ✅ pass | lowest Maplewood share 27% (P5); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 69%, P3 70%; Cleaning 48% of P8's calls (46% in P1); Landscaping 50% of P9's (21% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 4000 calls each) | ✅ pass | +0.3 and +1.6 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 12 (S1): every Level 12 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ✅ pass | met by 23 min (100% of sessions); first call at 1 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ✅ pass | 0 warnings; reasons agree: yes |
| R11 | No customer above twice their district's average, in the pick itself (every 20th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Dawson in P11, Westbridge), in 550 picks; over 1000-call sessions 2.59× (Collins in P7, Maplewood), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 4.60× (Collins in P9, Maplewood) |
| R12 | Every Level 12 Westbridge customer with a job of their own calls in 9 of 10 fifty-call sessions, each on their own, and each customer sharing a job type in at least 1 of 3 (S1, S5) | ✅ pass | own job, lowest: S1 Vasquez 91.2%, S5 Vasquez 90.6% (under 9 in 10: S1 none; S5 none); the four lowest: S1 Vasquez 91.2%, Chen 93.2%, Moretti 95.5%, Parker 97.0%; S5 Vasquez 90.6%, Chen 93.8%, Moretti 95.8%, Parker 98.0%; shared type, lowest: S1 Ellis 34.5%, S5 Ellis 35.1%; for information, sessions in which every own-job customer called (the reading before 2026-12-24): S1 73.0%, S5 73.7% |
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
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 80% | 11.3% | 0.2–11.4% | 2.59× (Russo) | 0 |
| Gameplay's Studio save (the six others met, one job each) | 80% | 11.3% | 0.3–11.5% | 2.66× (Russo) | 0 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 14 | Collins 4.3%, 2.00× | Grant 4.3%, 2.00× | Rivera 0.5%, 0.25× |
| Westbridge | 16 | Becker 8.7%, 2.00× | Hayes 8.7%, 2.00× | Young 1.3%, 0.30× |

