# Call-selection simulation: 1bd90b9 with the ten bicycle deliveries switched on (Level 12)

Source: a clean checkout of 1bd90b9, with one change in QA's scratch copy only: the ten bicycle deliveries not pending (Jobs' bikeDelivery). A quick run (300 calls a profile, 200 sessions), for the shared-route rule: its R1 to R12 are Level 11 requirements and don't apply at Level 12. Level 12. Version 6 window on: true. 300 calls a profile; 200 sessions of 50 calls.

## 1. What can ring at Level 11 (a settled save, everyone free)

Customer jobs in Config/NPCs: 164. CallService.offersFor gives 81 offers; QA's reasons below agree with it: NO.

Different jobs that can ring: **65**: 6 Maplewood, 59 Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about 59 in 65 = 91%, before the last-two-jobs rule and the delivery cap.

| Reason | Customer jobs |
|---|---|
| below the six-level window | 71 |
| can ring | 83 |
| pending: its pay and XP wait for Julie | 10 |

Maplewood jobs that can ring: CenterGardening, FencePainting, GroundsMowing, HomeCleaning, MixedRoute, PressureWashing.

**Westbridge, job by job:**

| Customer | Job | Level | Can ring? |
|---|---|---|---|
| Becker (Harvest Foods) | DryGoodsRun | 12 | yes |
| Becker (Harvest Foods) | HarvestAisleSweep | 11 | yes |
| Becker (Harvest Foods) | HarvestCrossAisleSweep | 11 | yes |
| Becker (Harvest Foods) | HarvestLotCleanup | 11 | yes |
| Becker (Harvest Foods) | HarvestServiceWash | 11 | yes |
| Becker (Harvest Foods) | HarvestStripLeaves | 11 | yes |
| Becker (Harvest Foods) | KitchenIngredients | 11 | yes |
| Becker (Harvest Foods) | KitchenSupply | 12 | yes |
| Becker (Harvest Foods) | StorefrontWindows | 11 | yes |
| Bennett (Westbridge Town Hall) | AcademyDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | CommunityNotices | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallDocuments | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallLawn | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallPorticoWash | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallSweep | 11 | yes |
| Bennett (Westbridge Town Hall) | TownHallWindows | 11 | pending: its pay and XP wait for Julie |
| Chen (Star Laundry) | CollectionRoute | 12 | yes |
| Chen (Star Laundry) | GarmentCollection | 12 | yes |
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
| Hayes (Junction Freight & Parcel) | ParcelRound | 12 | yes |
| Hayes (Junction Freight & Parcel) | ShopParcels | 12 | yes |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | 11 | yes |
| Jensen (Motor Row Collision & Recovery) | CollectionDetail | 11 | yes |
| Moretti (The Copper Spoon) | CateringDrop | 12 | yes |
| Moretti (The Copper Spoon) | EventServing | 12 | yes |
| Ortiz (Westbridge Produce) | FrontageLeaves | 11 | yes |
| Ortiz (Westbridge Produce) | MarketRestock | 12 | yes |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceLotCleanup | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceOrder | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRackSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceRound | 12 | yes |
| Ortiz (Westbridge Produce) | ProduceStagingSweep | 11 | yes |
| Ortiz (Westbridge Produce) | ProduceWindows | 11 | yes |
| Parker (Lakeside Event Rentals) | EventSetup | 12 | yes |
| Parker (Lakeside Event Rentals) | EventTearDown | 12 | yes |
| Quinn (Premier Automotive) | ShowroomDetail | 11 | yes |
| Sawyer (Sawyer Lumber) | AcademySupplies | 11 | yes |
| Sawyer (Sawyer Lumber) | HardwareAutoService | 11 | yes |
| Sawyer (Sawyer Lumber) | HartwellRestock | 12 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashNorth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerCarParkWashSouth | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStaffLotCleanup | 11 | yes |
| Sawyer (Sawyer Lumber) | SawyerStoreSweep | 11 | pending: its pay and XP wait for Julie |
| Sawyer (Sawyer Lumber) | YardCleanup | 11 | yes |
| Turner (Westbridge Commercial Motors) | FleetDetail | 11 | yes |
| Vasquez (Brightwater Linen) | LinenDelivery | 12 | yes |
| Vasquez (Brightwater Linen) | LinenRound | 12 | yes |
| Young (Economy Motors) | LotDetail | 11 | yes |

**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):

| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |
|---|---|---|---|
| No bike | 0 | 60 | 5 |
| Bike, nothing fitted | 0 | 60 | 5 |
| Bike and basket | 2 | 60 | 5 |
| Bike, basket and panniers | 4 | 65 | 0 |

## 2. 300 calls a profile

| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |
|---|---|---|---|---|---|---|---|---|---|---|
| P1 | Settled at Level 11: bike with basket and panniers, accepts every call | 71% (212 of 300) | 62 (6 + 56) | 29 (15) | 2% | 5% | 2 | 1 | 4 | 19 |
| P2 | Settled: no bike (no cargo), accepts every call | 69% (206 of 300) | 58 (5 + 53) | 30 (16) | 1% | 8% | 2 | 1 | 5 | 19 |
| P3 | Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in) | 72% (215 of 300) | 58 (5 + 53) | 30 (16) | 0% | 4% | 2 | 1 | 4 | 19 |
| P4 | Settled: bike with the basket only | 74% (223 of 300) | 57 (5 + 52) | 28 (15) | 1% | 5% | 2 | 1 | 4 | 20 |
| P5 | Settled: standing in Westbridge at the start | 68% (203 of 300) | 60 (6 + 54) | 27 (14) | 0% | 5% | 2 | 1 | 4 | 19 |
| P6 | Settled: declines every Maplewood call | 76% (227 of 300) | 63 (6 + 57) | 29 (16) | 0% | 1% | 2 | 1 | 3 | 28 |
| P7 | Settled: mixed answers (70% accept, 20% decline, 10% missed) | 72% (217 of 300) | 63 (6 + 57) | 28 (16) | 1% | 4% | 2 | 1 | 4 | 25 |
| P8 | Settled: on the Cleaning course | 76% (228 of 300) | 60 (6 + 54) | 29 (16) | 1% | 5% | 2 | 1 | 4 | 19 |
| P9 | Settled: Preferred Work Landscaping | 79% (236 of 300) | 58 (6 + 52) | 27 (14) | 0% | 3% | 1 | 1 | 3 | 18 |
| P10 | Just reached Level 11 (Westbridge's introductions start now), accepts every call | 70% (209 of 300) | 63 (6 + 57) | 30 (16) | 1% | 5% | 2 | 1 | 4 | 19 |
| P11 | Just reached Level 11, declines every Maplewood call | 62% (185 of 300) | 63 (6 + 57) | 30 (16) | 2% | 7% | 2 | 1 | 9 | 32 |
| P12 | Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined) | 70% (211 of 300) | 63 (6 + 57) | 30 (16) | 1% | 5% | 2 | 1 | 9 | 28 |
| P13 | Settled at Level 12 (for Gameplay's figure; everyone met) | 71% (212 of 300) | 62 (6 + 56) | 30 (16) | 0% | 3% | 2 | 1 | 4 | 19 |

**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were **identical, call for call**. CallService never reads the player's position; only the ride to each job (timing) changes.

**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).

| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |
|---|---|---|---|---|---|
| P1 | Bennett 10% | Becker 9% | 19% | 3 | 1 |
| P2 | Bennett 9% | Sawyer 9% | 18% | 3 | 1 |
| P3 | Sawyer 9% | Becker 8% | 18% | 3 | 1 |
| P4 | Sawyer 13% | Bennett 11% | 24% | 3 | 1 |
| P5 | Ortiz 9% | Sawyer 8% | 17% | 3 | 1 |
| P6 | Hayes 11% | Sawyer 9% | 20% | 3 | 1 |
| P7 | Ortiz 10% | Bennett 9% | 19% | 3 | 1 |
| P8 | Sawyer 13% | Becker 11% | 24% | 3 | 1 |
| P9 | Bennett 15% | Sawyer 13% | 28% | 3 | 1 |
| P10 | Becker 8% | Ortiz 8% | 17% | 3 | 1 |
| P11 | Sawyer 9% | Ortiz 8% | 18% | 3 | 1 |
| P12 | Sawyer 10% | Becker 9% | 19% | 3 | 1 |
| P13 | Sawyer 12% | Hayes 9% | 21% | 3 | 1 |

**Westbridge calls by job** (calls in each 1,000-call profile):

| # | AcademyDocuments | AcademySupplies | CateringDrop | CollectionDetail | CollectionRoute | CommunityNotices | ContractDetail | DryGoodsRun | EventServing | EventSetup | EventSupplies | EventTearDown | ExteriorDetail | FleetDetail | ForecourtWash | FrontageLeaves | GarmentCollection | HardwareAutoService | HartwellRestock | HarvestAisleSweep | HarvestCrossAisleSweep | HarvestLotCleanup | HarvestServiceWash | HarvestStripLeaves | JunctionForecourtLeaves | JunctionOfficeWindows | KitchenIngredients | KitchenSupply | LinenDelivery | LinenRound | LotDetail | MarketRestock | OfficeParcel | ParcelEconomy | ParcelPremier | ParcelRound | ProduceForecourtWash | ProduceLotCleanup | ProduceOrder | ProduceRackSweep | ProduceRound | ProduceStagingSweep | ProduceWindows | SawyerCarParkCleanup | SawyerCarParkWashNorth | SawyerCarParkWashSouth | SawyerForecourtLeaves | SawyerStaffLotCleanup | ServiceDetail | ShopParcels | ShowroomDetail | StorefrontWindows | TownHallDocuments | TownHallForecourtLeaves | TownHallLawn | TownHallPorticoWash | TownHallSweep | WarehouseSweep | YardCleanup |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| P1 | 2 | 1 | 6 | 1 | 6 | 3 | 9 | 2 | 9 | 10 | 2 | 10 | 9 | 4 | 9 | 2 | 7 | 3 | 1 | 4 | 3 | 3 | 4 | 5 | 5 | 4 | 0 | 2 | 3 | 3 | 0 | 2 | 2 | 1 | 1 | 1 | 3 | 2 | 0 | 2 | 1 | 3 | 3 | 4 | 4 | 3 | 2 | 3 | 1 | 2 | 4 | 3 | 4 | 6 | 5 | 5 | 6 | 3 | 4 |
| P2 | 3 | 1 | 9 | 1 | 0 | 3 | 9 | 2 | 10 | 9 | 2 | 9 | 8 | 3 | 10 | 3 | 9 | 3 | 2 | 3 | 4 | 2 | 2 | 3 | 3 | 3 | 0 | 3 | 9 | 0 | 3 | 3 | 1 | 2 | 2 | 0 | 2 | 3 | 0 | 2 | 0 | 3 | 3 | 3 | 3 | 4 | 2 | 4 | 1 | 2 | 2 | 3 | 3 | 5 | 4 | 5 | 5 | 4 | 4 |
| P3 | 1 | 2 | 8 | 3 | 0 | 4 | 12 | 3 | 10 | 11 | 1 | 12 | 11 | 1 | 11 | 3 | 7 | 2 | 1 | 3 | 4 | 3 | 4 | 4 | 4 | 3 | 0 | 2 | 9 | 0 | 3 | 1 | 2 | 2 | 2 | 0 | 2 | 3 | 0 | 3 | 0 | 3 | 5 | 4 | 4 | 3 | 5 | 3 | 3 | 1 | 1 | 2 | 2 | 4 | 5 | 3 | 3 | 3 | 4 |
| P4 | 5 | 3 | 6 | 3 | 0 | 4 | 9 | 3 | 8 | 9 | 5 | 8 | 8 | 2 | 6 | 4 | 7 | 3 | 3 | 3 | 3 | 3 | 3 | 3 | 3 | 4 | 0 | 2 | 8 | 0 | 1 | 4 | 2 | 2 | 2 | 0 | 4 | 5 | 0 | 4 | 0 | 4 | 4 | 5 | 5 | 4 | 5 | 5 | 3 | 2 | 0 | 2 | 4 | 5 | 5 | 5 | 4 | 3 | 6 |
| P5 | 2 | 1 | 7 | 4 | 5 | 2 | 9 | 1 | 9 | 9 | 2 | 8 | 9 | 0 | 9 | 5 | 6 | 2 | 1 | 3 | 3 | 4 | 3 | 3 | 5 | 3 | 0 | 1 | 5 | 6 | 0 | 1 | 2 | 0 | 1 | 1 | 4 | 3 | 0 | 4 | 2 | 4 | 3 | 3 | 4 | 4 | 3 | 4 | 1 | 2 | 3 | 4 | 1 | 5 | 4 | 3 | 3 | 4 | 3 |
| P6 | 2 | 2 | 6 | 2 | 7 | 2 | 8 | 3 | 8 | 8 | 3 | 8 | 8 | 2 | 10 | 3 | 6 | 1 | 3 | 4 | 3 | 4 | 3 | 4 | 3 | 5 | 0 | 2 | 8 | 8 | 2 | 3 | 4 | 3 | 3 | 3 | 3 | 4 | 0 | 4 | 3 | 3 | 3 | 4 | 4 | 4 | 3 | 4 | 2 | 3 | 1 | 4 | 2 | 3 | 3 | 4 | 4 | 5 | 3 |
| P7 | 3 | 3 | 6 | 1 | 1 | 3 | 8 | 2 | 8 | 8 | 2 | 10 | 7 | 3 | 10 | 4 | 2 | 1 | 2 | 4 | 3 | 3 | 4 | 4 | 4 | 4 | 0 | 3 | 7 | 7 | 2 | 2 | 3 | 2 | 1 | 1 | 4 | 4 | 0 | 4 | 3 | 4 | 5 | 4 | 5 | 3 | 4 | 2 | 2 | 3 | 1 | 3 | 2 | 5 | 5 | 5 | 5 | 4 | 2 |
| P8 | 2 | 2 | 4 | 2 | 2 | 1 | 6 | 3 | 10 | 9 | 1 | 8 | 6 | 1 | 6 | 8 | 5 | 2 | 0 | 4 | 4 | 4 | 5 | 7 | 7 | 6 | 0 | 2 | 3 | 2 | 3 | 1 | 1 | 1 | 1 | 2 | 3 | 4 | 0 | 4 | 1 | 4 | 4 | 6 | 5 | 5 | 8 | 6 | 4 | 0 | 3 | 5 | 0 | 7 | 8 | 4 | 5 | 6 | 5 |
| P9 | 0 | 2 | 3 | 3 | 1 | 0 | 6 | 1 | 7 | 6 | 1 | 8 | 5 | 0 | 5 | 19 | 3 | 2 | 1 | 2 | 2 | 2 | 3 | 20 | 20 | 2 | 0 | 0 | 2 | 2 | 1 | 1 | 1 | 1 | 2 | 1 | 2 | 3 | 0 | 2 | 1 | 2 | 2 | 3 | 3 | 2 | 21 | 3 | 0 | 2 | 2 | 4 | 1 | 19 | 19 | 3 | 2 | 2 | 3 |
| P10 | 2 | 1 | 6 | 1 | 7 | 2 | 9 | 1 | 8 | 10 | 1 | 9 | 9 | 3 | 9 | 3 | 6 | 2 | 2 | 4 | 3 | 4 | 5 | 4 | 2 | 3 | 0 | 1 | 7 | 6 | 2 | 2 | 1 | 2 | 1 | 1 | 4 | 4 | 0 | 3 | 2 | 3 | 4 | 3 | 3 | 3 | 3 | 3 | 1 | 2 | 3 | 3 | 2 | 6 | 4 | 4 | 4 | 3 | 3 |
| P11 | 1 | 2 | 4 | 2 | 5 | 1 | 7 | 1 | 7 | 7 | 2 | 8 | 7 | 2 | 8 | 3 | 5 | 2 | 2 | 3 | 3 | 2 | 4 | 3 | 4 | 4 | 0 | 2 | 4 | 5 | 1 | 2 | 2 | 2 | 2 | 1 | 4 | 3 | 0 | 3 | 3 | 3 | 4 | 4 | 4 | 4 | 3 | 4 | 1 | 1 | 1 | 4 | 1 | 4 | 4 | 3 | 2 | 2 | 3 |
| P12 | 3 | 3 | 7 | 2 | 6 | 2 | 7 | 2 | 8 | 9 | 1 | 8 | 8 | 1 | 8 | 4 | 6 | 2 | 2 | 4 | 5 | 4 | 3 | 3 | 2 | 3 | 0 | 2 | 5 | 4 | 2 | 4 | 2 | 3 | 1 | 2 | 3 | 3 | 0 | 4 | 2 | 2 | 4 | 4 | 4 | 5 | 3 | 4 | 1 | 2 | 2 | 3 | 3 | 4 | 5 | 4 | 4 | 4 | 3 |
| P13 | 2 | 2 | 5 | 2 | 5 | 3 | 8 | 2 | 6 | 8 | 2 | 8 | 8 | 1 | 8 | 2 | 5 | 2 | 3 | 4 | 4 | 3 | 5 | 4 | 4 | 4 | 0 | 2 | 6 | 6 | 4 | 0 | 2 | 2 | 3 | 3 | 3 | 3 | 0 | 2 | 2 | 3 | 2 | 5 | 5 | 5 | 5 | 4 | 1 | 3 | 1 | 3 | 1 | 4 | 5 | 4 | 3 | 5 | 5 |

**P1, calls by job:** PressureWashing 20, FencePainting 19, MixedRoute 15, HomeCleaning 14, GroundsMowing 11, EventSetup 10, EventTearDown 10, CenterGardening 9, ContractDetail 9, EventServing 9, ExteriorDetail 9, ForecourtWash 9, GarmentCollection 7, CateringDrop 6, CollectionRoute 6, TownHallForecourtLeaves 6, TownHallSweep 6, HarvestStripLeaves 5, JunctionForecourtLeaves 5, TownHallLawn 5, TownHallPorticoWash 5, FleetDetail 4, HarvestAisleSweep 4, HarvestServiceWash 4, JunctionOfficeWindows 4, SawyerCarParkCleanup 4, SawyerCarParkWashNorth 4, ShowroomDetail 4, TownHallDocuments 4, YardCleanup 4, CommunityNotices 3, HardwareAutoService 3, HarvestCrossAisleSweep 3, HarvestLotCleanup 3, LinenDelivery 3, LinenRound 3, ProduceForecourtWash 3, ProduceStagingSweep 3, ProduceWindows 3, SawyerCarParkWashSouth 3, SawyerStaffLotCleanup 3, StorefrontWindows 3, WarehouseSweep 3, AcademyDocuments 2, DryGoodsRun 2, EventSupplies 2, FrontageLeaves 2, KitchenSupply 2, MarketRestock 2, OfficeParcel 2, ProduceLotCleanup 2, ProduceRackSweep 2, SawyerForecourtLeaves 2, ShopParcels 2, AcademySupplies 1, CollectionDetail 1, HartwellRestock 1, ParcelEconomy 1, ParcelPremier 1, ParcelRound 1, ProduceRound 1, ServiceDetail 1.

**Answers:** what each profile accepted.

| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |
|---|---|---|---|
| P1 | 300 | 71% | 941 |
| P2 | 300 | 69% | 925 |
| P3 | 300 | 72% | 963 |
| P4 | 300 | 74% | 920 |
| P5 | 300 | 68% | 962 |
| P6 | 227 | 100% | 643 |
| P7 | 215 | 73% | 732 |
| P8 | 300 | 76% | 939 |
| P9 | 300 | 79% | 1028 |
| P10 | 300 | 70% | 956 |
| P11 | 185 | 100% | 554 |
| P12 | 216 | 98% | 641 |
| P13 | 300 | 71% | 958 |

**P10, Westbridge introductions:** Bennett at 3 min, Ortiz at 6 min, Sawyer at 9 min, Hayes at 12 min, Delgado at 15 min, Becker at 18 min, Chen at 21 min, Parker at 24 min, Dawson at 32 min, Ellis at 35 min, Jensen at 35 min, Quinn at 35 min, Turner at 35 min, Young at 35 min, Vasquez at 41 min, Moretti at 44 min.

**P11, Westbridge introductions:** Bennett at 4 min, Ortiz at 7 min, Sawyer at 10 min, Hayes at 13 min, Becker at 16 min, Dawson at 19 min, Delgado at 22 min, Chen at 25 min, Parker at 28 min, Ellis at 42 min, Jensen at 42 min, Quinn at 42 min, Turner at 42 min, Young at 42 min, Vasquez at 45 min, Moretti at 48 min.

**P12, Westbridge introductions:** Bennett at 3 min, Ortiz at 6 min, Sawyer at 9 min, Hayes at 12 min, Becker at 15 min, Dawson at 18 min, Delgado at 21 min, Chen at 24 min, Parker at 27 min, Vasquez at 30 min, Moretti at 38 min, Ellis at 41 min, Jensen at 41 min, Quinn at 41 min, Turner at 41 min, Young at 41 min.

## 3. 200 sessions of 50 calls, like Julie's

An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).

**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.

**Westbridge in 50 calls:**

| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |
|---|---|---|---|---|---|
| S1. Accepts every call | 33.6 (29–38) | 30.4 | 3.2 | 8.0% | 154 |
| S2. Accepts every call, on the Cleaning course | 33.5 (29–38) | 29.6 | 3.9 | 11.5% | 155 |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 33.6 (29–38) | 30.3 | 3.3 | 5.0% | 115 |
| S4. Settled save (everyone met), accepts every call | 34.6 (30–38) | 29.2 | 5.5 | 26.0% | 154 |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 30.0 (26–34) | 28.0 | 2.1 | 2.5% | 96 |
| S6. Julie's way, every Maplewood call declined | 28.8 (25–33) | 27.2 | 1.7 | 1.5% | 87 |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 30.5 (26–35) | 28.0 | 2.5 | 3.5% | 95 |

**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).

| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 48 | 1.5% | 44 | 0.0% | 0.0% | 0.0% |
| S2. Accepts every call, on the Cleaning course | 0.0% | 48 | 8.5% | 44 | 0.0% | 0.0% | 0.0% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 48 | 3.5% | 42 | 0.0% | 0.0% | 0.0% |
| S4. Settled save (everyone met), accepts every call | 1.5% | 50 | 1.0% | 50 | 0.0% | 0.0% | 0.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 43 | 7.0% | 36 | 0.0% | 0.0% | 0.0% |
| S6. Julie's way, every Maplewood call declined | 0.0% | 41 | 8.0% | 33 | 0.0% | 0.0% | 0.0% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 43 | 13.0% | 36 | 0.0% | 0.0% | 0.0% |

**Variety, customers and timing:** ("built": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)

| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |
|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 0.0% | 2.5% | 13.3% | 8.8% | 2.9 | 6 | 45 (100.0%) |
| S2. Accepts every call, on the Cleaning course | 0.0% | 0.0% | 13.4% | 9.7% | 2.9 | 7 | 44 (100.0%) |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 0.0% | 1.5% | 13.4% | 8.7% | 2.9 | 6 | 45 (100.0%) |
| S4. Settled save (everyone met), accepts every call | 0.0% | 0.5% | 12.6% | 8.2% | 2.8 | 1 | – (already met) |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 0.0% | 4.0% | 12.1% | 10.0% | 2.9 | 5 | 46 (100.0%) |
| S6. Julie's way, every Maplewood call declined | 0.0% | 8.0% | 12.0% | 10.1% | 2.9 | 4 | 46 (100.0%) |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 0.0% | 4.5% | 12.2% | 9.8% | 2.9 | 5 | 45 (100.0%) |

**Each Westbridge job type in 50 calls:** the share of sessions it rang in (55 built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.

| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |
|---|---|---|---|---|---|---|---|---|
| S1. Accepts every call | 55 | KitchenIngredients 0.0% | ProduceOrder 0.0% | 42 / 45 / 48 | 2; 3; 3 | 100.0% | 54.5% | 5: Ellis 20.5% – Quinn 30.5% |
| S2. Accepts every call, on the Cleaning course | 55 | KitchenIngredients 0.0% | ProduceOrder 0.0% | 27 / 34 / 50 | 2; 3; 4 | 99.0% | 24.5% | 5: Quinn 22.5% – Jensen 32.5% |
| S3. Mixed answers (70% accept, 20% decline, 10% missed) | 55 | KitchenIngredients 0.0% | ProduceOrder 0.0% | 42 / 45 / 49 | 2; 2; 3 | 100.0% | 42.5% | 5: Quinn 20.0% – Jensen 28.5% |
| S4. Settled save (everyone met), accepts every call | 55 | KitchenIngredients 0.0% | ProduceOrder 0.0% | 43 / 43 / 48 | 2; 3; 4 | 99.0% | 72.0% | 5: Ellis 24.5% – Quinn 33.0% |
| S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined | 55 | KitchenIngredients 0.0% | ProduceOrder 0.0% | 45 / 47 / 53 | 2; 2; 3 | 100.0% | 42.0% | 5: Turner 17.0% – Jensen 24.5% |
| S6. Julie's way, every Maplewood call declined | 55 | KitchenIngredients 0.0% | ProduceOrder 0.0% | 46 / 48 / 55 | 2; 2; 3 | 100.0% | 29.0% | 5: Quinn 15.5% – Ellis 24.5% |
| S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site | 52 | KitchenIngredients 0.0% | ProduceOrder 0.0% | 42 / 43 / 44 | 2; 2; 3 | 100.0% | 38.5% | 5: Jensen 18.0% – Turner 27.0% |

**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):

| Job type | Jobs | S1 | S4 | S5 |
|---|---|---|---|---|
| KitchenIngredients | 1 | 0.0% | 0.0% | 0.0% |
| ProduceOrder | 1 | 0.0% | 0.0% | 0.0% |
| OfficeParcel | 1 | 31.5% | 36.0% | 35.0% |
| AcademySupplies | 1 | 32.5% | 23.5% | 29.5% |
| ParcelEconomy | 1 | 33.0% | 24.5% | 31.0% |
| KitchenSupply | 1 | 33.5% | 33.5% | 29.0% |
| HartwellRestock | 1 | 34.5% | 28.0% | 32.5% |
| ParcelPremier | 1 | 34.5% | 34.5% | 27.5% |
| DryGoodsRun | 1 | 35.0% | 33.0% | 31.0% |
| EventSupplies | 1 | 36.0% | 33.0% | 31.0% |
| HardwareAutoService | 1 | 36.5% | 33.5% | 32.5% |
| MarketRestock | 1 | 37.5% | 32.5% | 42.0% |
| ShopParcels | 1 | 39.0% | 38.0% | 30.5% |
| ParcelRound | 1 | 40.0% | 33.0% | 36.5% |
| ProduceRound | 1 | 40.0% | 31.0% | 47.0% |
| AcademyDocuments | 1 | 44.5% | 33.0% | 42.5% |
| HarvestServiceWash | 1 | 49.5% | 48.5% | 45.0% |
| SawyerCarParkWashNorth | 1 | 49.5% | 49.5% | 49.5% |
| TownHallDocuments | 1 | 49.5% | 41.0% | 49.5% |
| StorefrontWindows | 1 | 52.0% | 49.5% | 48.0% |
| YardCleanup | 1 | 52.0% | 46.0% | 53.5% |
| HarvestLotCleanup | 1 | 52.5% | 53.0% | 50.5% |
| SawyerForecourtLeaves | 1 | 52.5% | 50.0% | 47.0% |
| JunctionOfficeWindows | 1 | 53.0% | 55.0% | 56.5% |
| HarvestAisleSweep | 1 | 54.5% | 50.0% | 47.0% |
| HarvestStripLeaves | 1 | 54.5% | 51.5% | 51.0% |
| SawyerStaffLotCleanup | 1 | 55.0% | 45.5% | 50.5% |
| SawyerCarParkCleanup | 1 | 55.5% | 47.5% | 51.5% |
| CommunityNotices | 1 | 56.0% | 40.5% | 45.5% |
| ProduceRackSweep | 1 | 56.0% | 53.0% | 56.5% |
| ProduceForecourtWash | 1 | 56.5% | 41.0% | 51.5% |
| ProduceLotCleanup | 1 | 58.0% | 56.5% | 63.0% |
| ProduceStagingSweep | 1 | 58.0% | 54.0% | 58.5% |
| FrontageLeaves | 1 | 58.5% | 56.5% | 59.5% |
| WarehouseSweep | 1 | 59.5% | 58.5% | 61.5% |
| HarvestCrossAisleSweep | 1 | 60.0% | 54.0% | 47.5% |
| SawyerCarParkWashSouth | 1 | 60.5% | 50.0% | 57.5% |
| CateringDrop | 1 | 61.5% | 76.0% | 42.5% |
| CollectionRoute | 1 | 62.0% | 72.5% | 62.5% |
| LinenDelivery | 1 | 63.0% | 74.5% | 46.5% |
| ProduceWindows | 1 | 63.0% | 57.5% | 57.0% |
| LinenRound | 1 | 64.5% | 77.0% | 51.0% |
| GarmentCollection | 1 | 66.5% | 76.0% | 62.5% |
| JunctionForecourtLeaves | 1 | 67.5% | 52.5% | 61.0% |
| TownHallForecourtLeaves | 1 | 69.0% | 57.5% | 63.0% |
| TownHallPorticoWash | 1 | 72.0% | 60.0% | 67.5% |
| TownHallLawn | 1 | 73.0% | 59.5% | 73.0% |
| TownHallSweep | 1 | 75.0% | 64.5% | 68.5% |
| ContractDetail | 1 | 82.0% | 88.5% | 83.0% |
| EventServing | 1 | 84.0% | 91.0% | 73.5% |
| EventSetup | 1 | 85.0% | 90.0% | 73.5% |
| ForecourtWash | 1 | 85.0% | 90.5% | 76.0% |
| ExteriorDetail | 1 | 88.0% | 95.0% | 74.5% |
| EventTearDown | 1 | 88.5% | 91.0% | 79.0% |
| DealerDetails | 5 | 90.5% | 93.5% | 80.5% |

## 4. The first Level 11 call: Mrs. Bennett's documents run (50 runs of 30 calls each)

Julie approved (L2): the first Level 11 call is Mrs. Bennett's documents run (TownHallDocuments), for every Level 11 player who hasn't done it, her own save included. Her introduction comes first. If the run is declined or missed, it comes back once after two other calls; after a second decline it joins the rotation at twice the chance. A save that has done it is left alone.

| # | Run | Mrs. Bennett known by the end | She called (in the run's calls) | Her introduction before her first call | The first call after her introduction is the documents run | Seconds from her introduction to it (mean, max) | The run's very first call is the documents run | Introduced at (minutes, mean) |
|---|---|---|---|---|---|---|---|---|
| FC-A | Just reached Level 11, accepts every call | 100.0% | 100.0% | 100.0% | 2.0% | 212 (at most 212) | 0.0% | 3.5 |
| FC-B | Just reached Level 11, declines the documents run the first time | 100.0% | 100.0% | 100.0% | 6.0% | 132 (at most 245) | 0.0% | 3.6 |
| FC-C | Just reached Level 11, misses the documents run the first time | 100.0% | 100.0% | 100.0% | 10.0% | 56 (at most 142) | 0.0% | 3.5 |
| FC-D | Just reached Level 11, declines the documents run twice | 100.0% | 100.0% | 100.0% | 0.0% | – | 0.0% | 3.6 |
| FC-E | A save like Julie's (everyone met but Mrs. Bennett, never introduced), from the moment she joins, accepts every call | 100.0% | 98.0% | 100.0% | 0.0% | – | 0.0% | 2.5 |
| FC-F | A save like Julie's, from the moment she joins, answered her way | 100.0% | 96.0% | 100.0% | 0.0% | – | 0.0% | 2.5 |
| FC-G | Settled save (the documents run done twice), accepts every call | 100.0% | 96.0% | 100.0% | – | – | 0.0% | – |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | 100.0% | 88.0% | 100.0% | 0.0% | – | 0.0% | 2.5 |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | 100.0% | 96.0% | 100.0% | 2.0% | 239 (at most 239) | 0.0% | 2.5 |

**Declined or missed:** when the documents run comes back.

| # | Run | Runs where it was declined or missed the first time | It rang again as the third call after (two other calls between) | It rang again within 3 calls | Declined twice | After the second decline, it rang again as the third call after |
|---|---|---|---|---|---|---|
| FC-B | Just reached Level 11, declines the documents run the first time | 15 | 0.0% | 0.0% | 0 | – |
| FC-C | Just reached Level 11, misses the documents run the first time | 24 | 0.0% | 0.0% | 0 | – |
| FC-D | Just reached Level 11, declines the documents run twice | 9 | 0.0% | 0.0% | 0 | – |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | 12 | 0.0% | 0.0% | 0 | – |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | 10 | 0.0% | 0.0% | 0 | – |

**Her introduction and the start of the session:** how long after the welcome her introduction comes, and whether calls wait for it. On a save like Julie's the run starts the moment she joins, so the 2-minute quiet start applies.

| # | Run | The welcome to her introduction (seconds, mean and most) | No call rang before her introduction, unless 60 seconds had passed |
|---|---|---|---|
| FC-A | Just reached Level 11, accepts every call | 180 (at most 180) | 0.0% |
| FC-B | Just reached Level 11, declines the documents run the first time | 180 (at most 180) | 0.0% |
| FC-C | Just reached Level 11, misses the documents run the first time | 180 (at most 180) | 0.0% |
| FC-D | Just reached Level 11, declines the documents run twice | 180 (at most 180) | 0.0% |
| FC-E | A save like Julie's (everyone met but Mrs. Bennett, never introduced), from the moment she joins, accepts every call | – | 0.0% |
| FC-F | A save like Julie's, from the moment she joins, answered her way | – | 0.0% |
| FC-H | A save like Julie's, from the moment she joins, declines the documents run the first time | – | 0.0% |
| FC-I | A save like Julie's, from the moment she joins, misses the documents run the first time | – | 0.0% |

## 5. The requirements, checked

Julie's approved figures (L1, L2): Westbridge 70% of calls at Levels 11–12; no customer above twice their district's average; the documents run first. The balance (R11) is read in the pick itself: every 50th pick of every profile without a course or Preferred Work is swept exactly, so no sampling (with either on, Julie decided the customers who do that work may call more, 2026-12-20; R6 judges those profiles). On a commit without Calls.pickCall, R11 compares the share over each session, allowing 10% for sampling (up to 2.2× the district's average).

**7 of 19 pass.**

| # | Requirement | Result | Measured |
|---|---|---|---|
| R1 | Every built Westbridge job type rings (at least 20 times in each Level 11 1,000-call profile; a family is one job type) | ❌ fail | fewest: 0 (KitchenIngredients in P1); the fewest one job of a shared type: 0 (LotDetail in P1) |
| R2 | Westbridge's share within 5 points of 70% (every profile but P8, P9) | ❌ fail | 62% (P11) to 76% (P6) |
| R3 | In 9 of 10 fifty-call sessions (S1, S4, S5): every built Westbridge job type rings, and the busiest gets at most twice the average | ❌ fail | S1: 0% and 2%; S4: 0% and 0%; S5: 0% and 4%; the lowest job type rings in 0% (S1), 0% (S4), 0% (S5) of sessions |
| R4 | The same job twice in a row under 2% of calls; the same customer twice in a row never | ❌ fail | same job at most 2.3%; same customer 0 times |
| R5 | Every Maplewood job that can ring rings; Maplewood keeps at least 25% | ❌ fail | lowest Maplewood share 24% (P6); every Maplewood job rang |
| R6 | No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill | ✅ pass | P2 69%, P3 72%; Cleaning 45% of P8's calls (39% in P1); Landscaping 50% of P9's (15% in P1) |
| R7 | Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, 300 calls each) | ❌ fail | +5.0 and -8.0 points |
| R8 | Where the player stands changes nothing (Julie kept it so) | ✅ pass | identical, call for call |
| R9 | Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10 | ❌ fail | met by 45 min (100% of sessions); first call at 6 min |
| R10 | No warnings from the game's code; QA's reasons agree with offersFor | ❌ fail | 0 warnings; reasons agree: no |
| R11 | No customer above twice their district's average, in the pick itself (every 50th pick of every profile without a course or Preferred Work, swept exactly) | ✅ pass | highest 2.00× (Parker in P5, Westbridge), in 66 picks; over 300-call sessions 2.72× (Sawyer in P13, Westbridge), sampling; with a course or Preferred Work (judged by R6, Julie's decision) 4.47× (Collins in P9, Maplewood) |
| R12 | Every Level 11 Westbridge customer calls, in 9 of 10 fifty-call sessions (S1, S5) | ❌ fail | S1 0%, S5 0%; every customer with a job of their own: S1 55%, S5 42% |
| 3 in 10 | No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5) | ✅ pass | S1 100%, S5 100% |
| FC1 | The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run | ❌ fail | FC-A 2%, FC-E 0%, FC-F 0% |
| FC2 | A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E) | ✅ pass | introduced in 100% of runs; before her first call in 100% |
| FC3 | Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D) | ❌ fail | FC-B 0%; FC-C 0%; FC-H 0%; FC-I 0%; after a second decline, as the third call again in 0% (FC-D) |
| FC5 | On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F) | ❌ fail | FC-E 0%, FC-F 0% of runs |
| FC4 | A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%) | ✅ pass | 0% of runs |
| W1 | Nothing pending is ever offered or rung (10 pending: SawyerStoreSweep, SpaBaySweep, SpaBirchLeaves, SpaWindows, TownHallWindows, TravelCenterCornerLeaves, TravelCenterLawn, TravelCenterShopSweep, TravelCenterWalkLeaves, TravelCenterWindows) | ✅ pass | 0 offers of one in 87818 picks; 0 calls of one rung |

## 6. A save like Julie's, every call declined (2000 calls each)

Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.

| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |
|---|---|---|---|---|---|
| Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep) | 69% | 9.8% | 0.7–10.4% | 1.98× (Grant) | 0 |
| Gameplay's Studio save (the six others met, one job each) | 69% | 9.6% | 0.7–10.6% | 1.92× (Collins) | 0 |

## 7. The customer balance in one pick (exact, no sampling)

A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.

| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |
|---|---|---|---|---|
| Maplewood | 14 | Alvarez 4.3%, 2.00× | Collins 4.3%, 2.00× | Wilson 0.5%, 0.25× |
| Westbridge | 16 | Bennett 8.7%, 2.00× | Ortiz 8.7%, 2.00× | Young 0.5%, 0.12× |

