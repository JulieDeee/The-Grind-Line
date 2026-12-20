# Call variety at Levels 11 and 12: rules at 7367ced

Source: 7367ced (HEAD 7367ced). Version 6 window on: true. 4000 calls a profile, 29 profiles: 116000 calls in all. Julie's directive, 2026-12-20, section 7.

**How:** QA's call simulator (tools/call-sim) runs the game's own CallService, Calls, MessageService and configs at this commit on a simulated clock, one player, with fixed seeds. "Eligible" is what CallService.offersFor offers on that profile's settled save (QA's reasons agree with it); "never offered" is an eligible customer and job that didn't ring once in the profile's calls. The six-level window and Julie's R11p rule are as built.

## 1. Each profile

| Profile | Westbridge | Maplewood | Jobs offered (of eligible) | Customer–job pairs offered (of eligible) | Eligible, never offered | Same job as the call before | Same customer as the call before | Job seen in the 5 calls before | Busiest customer (share of all calls) | Focus skill's share (without the focus) | From below the window (the fallback) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| L11 | 70.3% | 29.7% | 19 of 19 | 40 of 40 | none | 0.3% | 0.0% | 11.3% | Bennett (Westbridge Town Hall) 14.4% | – | none |
| L11 no bike | 70.1% | 29.9% | 17 of 17 | 38 of 38 | none | 0.6% | 0.0% | 13.1% | Bennett (Westbridge Town Hall) 14.8% | – | none |
| L11 Julie's way | 70.0% | 30.0% | 19 of 19 | 40 of 40 | none | 0.3% | 0.0% | 11.5% | Bennett (Westbridge Town Hall) 14.9% | – | none |
| L11 PW Landscaping | 50.5% | 49.5% | 19 of 19 | 40 of 40 | none | 1.9% | 0.0% | 14.4% | Collins (Community Center) 20.5% | Landscaping 51% (23%) | none |
| L11 PW PropertyMaintenance | 51.9% | 48.1% | 19 of 19 | 40 of 40 | none | 3.2% | 0.0% | 21.2% | Bennett (Westbridge Town Hall) 10.3% | PropertyMaintenance 49% (29%) | none |
| L11 PW Cleaning | 63.5% | 36.5% | 19 of 19 | 40 of 40 | none | 0.8% | 0.0% | 13.1% | Bennett (Westbridge Town Hall) 13.9% | Cleaning 50% (51%) | none |
| L11 PW AutomotiveCare | 80.3% | 19.7% | 19 of 19 | 39 of 40 | Collins (Community Center): PressureWashing | 0.1% | 0.0% | 35.2% | Delgado (Precision Auto Spa) 33.3% | AutomotiveCare 33% (9%) | none |
| L11 PW AnimalCare | 34.4% | 65.7% | 19 of 19 | 40 of 40 | none | 11.8% | 0.0% | 39.5% | Davis (Maplewood Apts 2A) 19.7% | AnimalCare 49% (0%) | 49.4% |
| L11 PW Logistics | 42.5% | 57.5% | 19 of 19 | 40 of 40 | none | 0.2% | 0.0% | 34.5% | Russo (Maple Market) 21.6% | Logistics 51% (12%) | none |
| L11 course Landscaping | 51.1% | 48.9% | 19 of 19 | 40 of 40 | none | 2.0% | 0.0% | 14.3% | Collins (Community Center) 19.7% | Landscaping 49% (23%) | none |
| L11 course PropertyMaintenance | 51.5% | 48.5% | 19 of 19 | 40 of 40 | none | 3.4% | 0.0% | 21.8% | Bennett (Westbridge Town Hall) 9.8% | PropertyMaintenance 50% (29%) | none |
| L11 course Cleaning | 63.8% | 36.2% | 19 of 19 | 40 of 40 | none | 0.7% | 0.0% | 13.8% | Bennett (Westbridge Town Hall) 13.6% | Cleaning 50% (51%) | none |
| L11 course AutomotiveCare | 80.2% | 19.9% | 19 of 19 | 40 of 40 | none | 0.1% | 0.0% | 35.1% | Delgado (Precision Auto Spa) 32.7% | AutomotiveCare 33% (9%) | none |
| L11 course AnimalCare | 34.8% | 65.2% | 19 of 19 | 40 of 40 | none | 12.4% | 0.0% | 40.9% | Davis (Maplewood Apts 2A) 19.9% | AnimalCare 50% (0%) | 50.4% |
| L11 course Logistics | 41.6% | 58.4% | 19 of 19 | 39 of 40 | Collins (Community Center): PressureWashing | 0.1% | 0.0% | 34.9% | Wilson (Hartwell Hardware) 21.8% | Logistics 50% (12%) | none |
| L12 | 69.7% | 30.4% | 23 of 23 | 41 of 41 | none | 1.0% | 0.0% | 8.3% | Becker (Harvest Foods) 9.0% | – | none |
| L12 no bike | 69.4% | 30.6% | 22 of 22 | 40 of 40 | none | 1.3% | 0.0% | 10.6% | Becker (Harvest Foods) 9.4% | – | none |
| L12 PW Landscaping | 51.5% | 48.5% | 23 of 23 | 41 of 41 | none | 4.8% | 0.0% | 25.6% | Collins (Community Center) 21.4% | Landscaping 50% (19%) | none |
| L12 PW PropertyMaintenance | 60.1% | 39.9% | 23 of 23 | 41 of 41 | none | 2.3% | 0.0% | 18.5% | Becker (Harvest Foods) 10.7% | PropertyMaintenance 51% (33%) | none |
| L12 PW Cleaning | 70.1% | 29.9% | 23 of 23 | 41 of 41 | none | 1.4% | 0.0% | 14.2% | Becker (Harvest Foods) 10.6% | Cleaning 51% (40%) | none |
| L12 PW AutomotiveCare | 79.8% | 20.2% | 23 of 23 | 41 of 41 | none | 0.3% | 0.0% | 34.2% | Delgado (Precision Auto Spa) 32.9% | AutomotiveCare 33% (6%) | none |
| L12 PW AnimalCare | 34.8% | 65.2% | 23 of 23 | 41 of 41 | none | 12.2% | 0.0% | 39.5% | Davis (Maplewood Apts 2A) 18.7% | AnimalCare 50% (0%) | 49.9% |
| L12 PW Logistics | 71.0% | 29.1% | 23 of 23 | 41 of 41 | none | 0.4% | 0.0% | 10.7% | Russo (Maple Market) 14.1% | Logistics 50% (22%) | none |
| L12 course Landscaping | 51.6% | 48.4% | 23 of 23 | 41 of 41 | none | 5.2% | 0.0% | 26.9% | Collins (Community Center) 21.2% | Landscaping 52% (19%) | none |
| L12 course PropertyMaintenance | 59.4% | 40.6% | 23 of 23 | 41 of 41 | none | 2.7% | 0.0% | 19.1% | Becker (Harvest Foods) 10.5% | PropertyMaintenance 49% (33%) | none |
| L12 course Cleaning | 68.7% | 31.3% | 23 of 23 | 41 of 41 | none | 1.5% | 0.0% | 14.3% | Becker (Harvest Foods) 9.7% | Cleaning 49% (40%) | none |
| L12 course AutomotiveCare | 80.2% | 19.8% | 23 of 23 | 41 of 41 | none | 0.3% | 0.0% | 33.8% | Delgado (Precision Auto Spa) 32.3% | AutomotiveCare 32% (6%) | none |
| L12 course AnimalCare | 34.6% | 65.4% | 23 of 23 | 41 of 41 | none | 12.3% | 0.0% | 40.3% | Davis (Maplewood Apts 2A) 19.4% | AnimalCare 50% (0%) | 50.2% |
| L12 course Logistics | 72.5% | 27.5% | 23 of 23 | 41 of 41 | none | 0.4% | 0.0% | 9.6% | Russo (Maple Market) 12.9% | Logistics 50% (22%) | none |

- **L11:** Level 11: settled (every customer it reaches met), bike with basket and panniers, accepts every call.
- **L11 no bike:** Level 11: settled, no bike (no cargo).
- **L11 Julie's way:** Level 11: just reached it (Westbridge's introductions start now), answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined).
- **L11 PW Landscaping:** Level 11: settled, Preferred Work Landscaping.
- **L11 PW PropertyMaintenance:** Level 11: settled, Preferred Work PropertyMaintenance.
- **L11 PW Cleaning:** Level 11: settled, Preferred Work Cleaning.
- **L11 PW AutomotiveCare:** Level 11: settled, Preferred Work AutomotiveCare.
- **L11 PW AnimalCare:** Level 11: settled, Preferred Work AnimalCare.
- **L11 PW Logistics:** Level 11: settled, Preferred Work Logistics.
- **L11 course Landscaping:** Level 11: settled, on the Landscaping course.
- **L11 course PropertyMaintenance:** Level 11: settled, on the PropertyMaintenance course.
- **L11 course Cleaning:** Level 11: settled, on the Cleaning course.
- **L11 course AutomotiveCare:** Level 11: settled, on the AutomotiveCare course.
- **L11 course AnimalCare:** Level 11: settled, on the AnimalCare course.
- **L11 course Logistics:** Level 11: settled, on the Logistics course.
- **L12:** Level 12: settled (every customer it reaches met), bike with basket and panniers, accepts every call.
- **L12 no bike:** Level 12: settled, no bike (no cargo).
- **L12 PW Landscaping:** Level 12: settled, Preferred Work Landscaping.
- **L12 PW PropertyMaintenance:** Level 12: settled, Preferred Work PropertyMaintenance.
- **L12 PW Cleaning:** Level 12: settled, Preferred Work Cleaning.
- **L12 PW AutomotiveCare:** Level 12: settled, Preferred Work AutomotiveCare.
- **L12 PW AnimalCare:** Level 12: settled, Preferred Work AnimalCare.
- **L12 PW Logistics:** Level 12: settled, Preferred Work Logistics.
- **L12 course Landscaping:** Level 12: settled, on the Landscaping course.
- **L12 course PropertyMaintenance:** Level 12: settled, on the PropertyMaintenance course.
- **L12 course Cleaning:** Level 12: settled, on the Cleaning course.
- **L12 course AutomotiveCare:** Level 12: settled, on the AutomotiveCare course.
- **L12 course AnimalCare:** Level 12: settled, on the AnimalCare course.
- **L12 course Logistics:** Level 12: settled, on the Logistics course.

## 2. By district and mechanic (share of all calls)

| Mechanic | Where | L11 | L11 Julie's way | L11 no bike | L12 | L12 no bike |
|---|---|---|---|---|---|---|
| CenterGardening | Maplewood | 1.1% | 1.0% | 0.9% | 2.7% | 2.6% |
| FencePainting | Maplewood | 4.7% | 4.9% | 6.1% | 6.5% | 7.9% |
| GroundsGardening | Maplewood | 2.2% | 1.8% | 1.9% | 0.0% | 0.0% |
| HardwareRoute | Maplewood | 2.4% | 2.5% | 0.0% | 0.0% | 0.0% |
| HomeCleaning | Maplewood | 3.8% | 4.1% | 4.1% | 4.1% | 4.7% |
| HouseCleaning | Maplewood | 4.5% | 4.6% | 6.1% | 0.0% | 0.0% |
| MixedRoute | Maplewood | 2.2% | 2.4% | 0.0% | 3.8% | 0.0% |
| GroundsMowing | both | 8.8% | 9.2% | 8.8% | 10.5% | 10.0% |
| LeafBlowing | both | 11.1% | 10.8% | 11.0% | 6.2% | 6.1% |
| PressureWashing | both | 13.7% | 13.5% | 15.4% | 15.0% | 16.9% |
| WindowCleaning | both | 11.0% | 10.0% | 10.2% | 5.3% | 5.3% |
| CarWash | Westbridge | 9.4% | 9.2% | 9.3% | 6.4% | 6.5% |
| CateringDrop | Westbridge | 0.0% | 0.0% | 0.0% | 2.7% | 2.4% |
| DryGoodsRun | Westbridge | 0.0% | 0.0% | 0.0% | 1.9% | 1.8% |
| EventSetup | Westbridge | 0.0% | 0.0% | 0.0% | 6.0% | 6.5% |
| FloorSweeping | Westbridge | 9.0% | 9.3% | 9.4% | 6.2% | 5.7% |
| GarmentCollection | Westbridge | 0.0% | 0.0% | 0.0% | 2.7% | 2.7% |
| GroundsCleanup | Westbridge | 8.9% | 9.1% | 9.2% | 6.3% | 6.2% |
| HartwellRestock | Westbridge | 0.0% | 0.0% | 0.0% | 2.3% | 2.2% |
| KitchenSupply | Westbridge | 0.0% | 0.0% | 0.0% | 1.7% | 2.3% |
| LinenDelivery | Westbridge | 0.0% | 0.0% | 0.0% | 2.7% | 2.8% |
| MarketRestock | Westbridge | 0.0% | 0.0% | 0.0% | 2.6% | 2.2% |
| ShopParcels | Westbridge | 0.0% | 0.0% | 0.0% | 2.2% | 2.5% |
| TownHallDocuments | Westbridge | 7.2% | 7.6% | 7.6% | 2.1% | 2.6% |
| **Westbridge, all** | | 70.3% | 70.0% | 70.1% | 69.7% | 69.4% |
| **Maplewood, all** | | 29.7% | 30.0% | 29.9% | 30.4% | 30.6% |

A mechanic is the job's `like` in Config/Jobs (the work it reuses), or the job itself.

## 3. By unlock level (the level each customer's job is offered from; share of all calls)

| Offered from level | L11 | L11 Julie's way | L11 no bike | L12 | L12 no bike |
|---|---|---|---|---|---|
| 4 | – | – | – | – | – |
| 6 | 11.8% (8) | 11.1% (8) | 10.8% (7) | – | – |
| 7 | 6.2% (6) | 6.8% (6) | 7.8% (6) | 11.4% (6) | 12.4% (6) |
| 8 | 4.5% (14) | 4.6% (14) | 6.5% (14) | 8.3% (14) | 10.9% (14) |
| 9 | 4.9% (3) | 5.1% (3) | 5.0% (3) | 6.8% (3) | 7.3% (3) |
| 10 | 2.2% (1) | 2.4% (1) | – | 3.8% (1) | – |
| 11 | 70.3% (8) | 70.0% (8) | 70.1% (8) | 44.9% (8) | 43.9% (8) |
| 12 | – | – | – | 24.8% (9) | 25.4% (9) |

In brackets: the customer–job pairs eligible from that level. The six-level window keeps the earlier levels' work.

## 4. By customer (share of their district's calls, and against their district's average customer)

| Customer | District | L11 | L11 Julie's way | L11 no bike | L12 | L12 no bike |
|---|---|---|---|---|---|---|
| Alvarez (12 Oak Ln) | Maplewood | 10.9%, 1.75× | 11.9%, 1.91× | 11.5%, 1.84× | 10.5%, 1.48× | 12.9%, 1.81× |
| Brooks (18 Oak Ln) | Maplewood | 4.5%, 0.73× | 4.8%, 0.77× | 7.2%, 1.15× | 8.7%, 1.22× | 10.9%, 1.52× |
| Collins (Community Center) | Maplewood | 13.7%, 2.19× | 10.6%, 1.69× | 12.8%, 2.05× | 15.9%, 2.23× | 13.4%, 1.87× |
| Cooper (Spoke & Pedal) | Maplewood | 1.3%, 0.22× | 1.3%, 0.21× | 2.0%, 0.32× | 2.1%, 0.30× | 2.9%, 0.40× |
| Davis (Maplewood Apts 2A) | Maplewood | 7.4%, 1.18× | 7.1%, 1.13× | 9.1%, 1.46× | – | – |
| Foster (Maplewood Park) | Maplewood | 12.7%, 2.03× | 13.7%, 2.19× | 12.4%, 1.98× | 12.5%, 1.75× | 12.5%, 1.75× |
| Grant (7 Birch Ct) | Maplewood | 11.5%, 1.84× | 12.1%, 1.93× | 11.8%, 1.88× | 13.3%, 1.87× | 13.1%, 1.84× |
| Harper (Threads) | Maplewood | 1.5%, 0.24× | 1.4%, 0.23× | 2.2%, 0.35× | 1.4%, 0.20× | 3.8%, 0.54× |
| Henderson (16 Oak Ln) | Maplewood | 1.3%, 0.22× | 1.0%, 0.16× | 1.5%, 0.24× | 2.6%, 0.37× | 3.1%, 0.43× |
| Kim (9 Birch Ct) | Maplewood | 1.5%, 0.24× | 1.3%, 0.20× | 1.8%, 0.29× | 2.2%, 0.31× | 3.3%, 0.47× |
| Nguyen (5 Birch Ct) | Maplewood | 5.6%, 0.90× | 6.0%, 0.96× | 8.5%, 1.36× | 9.5%, 1.33× | 12.2%, 1.70× |
| Priya (14 Oak Ln) | Maplewood | 1.1%, 0.17× | 1.3%, 0.20× | 2.0%, 0.32× | 2.1%, 0.30× | 2.6%, 0.37× |
| Reed (Maplewood Apts 2B) | Maplewood | 7.7%, 1.22× | 8.3%, 1.32× | 11.2%, 1.79× | – | – |
| Rivera (3 Birch Ct) | Maplewood | 1.2%, 0.19× | 1.3%, 0.20× | 1.9%, 0.31× | 2.7%, 0.38× | 4.0%, 0.56× |
| Russo (Maple Market) | Maplewood | 8.7%, 1.40× | 8.9%, 1.43× | 2.1%, 0.33× | 13.7%, 1.91× | 2.8%, 0.39× |
| Wilson (Hartwell Hardware) | Maplewood | 9.2%, 1.47× | 9.1%, 1.45× | 2.0%, 0.32× | 2.6%, 0.36× | 2.5%, 0.35× |
| Becker (Harvest Foods) | Westbridge | 14.1%, 0.98× | 13.1%, 0.92× | 13.2%, 0.93× | 12.9%, 1.42× | 13.5%, 1.49× |
| Bennett (Westbridge Town Hall) | Westbridge | 20.5%, 1.43× | 21.3%, 1.49× | 21.1%, 1.48× | 11.1%, 1.22× | 11.7%, 1.28× |
| Chen (Star Laundry) | Westbridge | – | – | – | 3.8%, 0.42× | 3.9%, 0.43× |
| Dawson (Westbridge Travel Center) | Westbridge | 13.0%, 0.91× | 12.7%, 0.89× | 12.8%, 0.90× | 9.6%, 1.06× | 8.6%, 0.95× |
| Delgado (Precision Auto Spa) | Westbridge | 13.3%, 0.93× | 13.1%, 0.92× | 13.2%, 0.93× | 9.2%, 1.01× | 9.4%, 1.04× |
| Hayes (Junction Freight & Parcel) | Westbridge | 12.8%, 0.90× | 13.2%, 0.93× | 13.4%, 0.94× | 12.0%, 1.32× | 11.9%, 1.31× |
| Moretti (The Copper Spoon) | Westbridge | – | – | – | 3.9%, 0.43× | 3.5%, 0.38× |
| Ortiz (Westbridge Produce) | Westbridge | 13.6%, 0.95× | 13.4%, 0.93× | 13.1%, 0.91× | 12.6%, 1.39× | 11.9%, 1.31× |
| Parker (Lakeside Event Rentals) | Westbridge | – | – | – | 8.5%, 0.94× | 9.3%, 1.02× |
| Sawyer (Sawyer Lumber) | Westbridge | 12.7%, 0.89× | 13.0%, 0.91× | 13.2%, 0.92× | 12.4%, 1.37× | 12.1%, 1.33× |
| Vasquez (Brightwater Linen) | Westbridge | – | – | – | 3.8%, 0.42× | 4.0%, 0.44× |

"–": not eligible on that profile (level, window or cargo).

## 5. By customer and job (calls per 1,000)

| Customer | Job | Mechanic | Offered from level | L11 | L11 Julie's way | L11 no bike | L12 | L12 no bike | Fewest in a focus profile (which) |
|---|---|---|---|---|---|---|---|---|---|
| Alvarez (12 Oak Ln) | FencePainting | FencePainting | 7 | 11.2 | 10.8 | 9.0 | 11.0 | 13.8 | 2.2 (L11 course AnimalCare) |
| Alvarez (12 Oak Ln) | HomeCleaning | HomeCleaning | 9 | 17.2 | 22.0 | 21.0 | 18.0 | 22.8 | 7.5 (L11 course AnimalCare) |
| Alvarez (12 Oak Ln) | PressureWashing | PressureWashing | 8 | 4.0 | 3.0 | 4.5 | 3.0 | 3.0 | 0.8 (L11 PW Landscaping) |
| Brooks (18 Oak Ln) | FencePainting | FencePainting | 7 | 10.5 | 13.0 | 17.2 | 19.5 | 24.8 | 6.2 (L11 course AnimalCare) |
| Brooks (18 Oak Ln) | PressureWashing | PressureWashing | 8 | 3.0 | 1.5 | 4.2 | 7.0 | 8.5 | 1.2 (L11 PW Landscaping) |
| Collins (Community Center) | CenterGardening | CenterGardening | 9 | 11.2 | 9.8 | 8.8 | 27.0 | 26.0 | 4.8 (L11 course Logistics) |
| Collins (Community Center) | GroundsGardening | GroundsGardening | 6 | 8.5 | 3.8 | 7.8 | – | – | 1.2 (L11 course AnimalCare) |
| Collins (Community Center) | GroundsMowing | GroundsMowing | 7 | 5.8 | 5.2 | 5.8 | 17.8 | 13.5 | 1.2 (L11 course AnimalCare) |
| Collins (Community Center) | LeafBlowing | LeafBlowing | 6 | 3.2 | 3.8 | 5.8 | – | – | 2.5 (L11 PW AutomotiveCare) |
| Collins (Community Center) | PressureWashing | PressureWashing | 8 | 1.0 | 1.5 | 0.8 | 3.5 | 1.5 | 0.0 (L11 PW AutomotiveCare) |
| Collins (Community Center) | WindowCleaning | WindowCleaning | 6 | 11.0 | 7.8 | 9.5 | – | – | 4.5 (L11 course AutomotiveCare) |
| Cooper (Spoke & Pedal) | PressureWashing | PressureWashing | 8 | 4.0 | 4.0 | 6.0 | 6.5 | 8.8 | 2.0 (L11 course Landscaping) |
| Davis (Maplewood Apts 2A) | HouseCleaning | HouseCleaning | 6 | 22.0 | 21.2 | 27.2 | – | – | 7.2 (L11 PW AnimalCare) |
| Foster (Maplewood Park) | GroundsGardening | GroundsGardening | 6 | 13.8 | 13.8 | 11.2 | – | – | 4.8 (L11 course AnimalCare) |
| Foster (Maplewood Park) | GroundsMowing | GroundsMowing | 7 | 10.2 | 13.5 | 10.5 | 31.2 | 31.5 | 4.5 (L11 course AnimalCare) |
| Foster (Maplewood Park) | LeafBlowing | LeafBlowing | 6 | 12.5 | 11.2 | 12.5 | – | – | 4.8 (L11 PW Logistics) |
| Foster (Maplewood Park) | PressureWashing | PressureWashing | 8 | 1.2 | 2.5 | 2.8 | 6.8 | 6.8 | 0.8 (L11 PW AnimalCare) |
| Grant (7 Birch Ct) | FencePainting | FencePainting | 7 | 11.0 | 13.5 | 11.5 | 13.0 | 11.8 | 4.5 (L11 PW Landscaping) |
| Grant (7 Birch Ct) | HomeCleaning | HomeCleaning | 9 | 20.2 | 19.2 | 20.0 | 23.2 | 24.0 | 8.8 (L11 course AnimalCare) |
| Grant (7 Birch Ct) | PressureWashing | PressureWashing | 8 | 3.0 | 3.5 | 3.8 | 4.2 | 4.5 | 0.5 (L11 PW Logistics) |
| Harper (Threads) | PressureWashing | PressureWashing | 8 | 4.5 | 4.2 | 6.5 | 4.2 | 11.8 | 1.8 (L11 PW AnimalCare) |
| Henderson (16 Oak Ln) | PressureWashing | PressureWashing | 8 | 4.0 | 3.0 | 4.5 | 8.0 | 9.5 | 1.2 (L11 course Landscaping) |
| Kim (9 Birch Ct) | PressureWashing | PressureWashing | 8 | 4.5 | 3.8 | 5.5 | 6.8 | 10.2 | 1.8 (L11 course AnimalCare) |
| Nguyen (5 Birch Ct) | FencePainting | FencePainting | 7 | 13.8 | 12.0 | 23.5 | 21.8 | 29.0 | 5.8 (L11 PW AutomotiveCare) |
| Nguyen (5 Birch Ct) | PressureWashing | PressureWashing | 8 | 3.0 | 6.0 | 2.0 | 7.0 | 8.2 | 1.5 (L11 course AutomotiveCare) |
| Priya (14 Oak Ln) | PressureWashing | PressureWashing | 8 | 3.2 | 3.8 | 6.0 | 6.5 | 8.0 | 1.5 (L11 course Logistics) |
| Reed (Maplewood Apts 2B) | HouseCleaning | HouseCleaning | 6 | 22.8 | 24.8 | 33.5 | – | – | 12.5 (L11 PW AnimalCare) |
| Rivera (3 Birch Ct) | PressureWashing | PressureWashing | 8 | 3.5 | 3.8 | 5.8 | 8.2 | 12.2 | 0.8 (L11 PW Logistics) |
| Russo (Maple Market) | MixedRoute | MixedRoute | 10 | 22.5 | 24.0 | – | 38.2 | – | 11.2 (L11 course Landscaping) |
| Russo (Maple Market) | PressureWashing | PressureWashing | 8 | 3.5 | 2.8 | 6.2 | 3.2 | 8.5 | 1.0 (L11 course Logistics) |
| Wilson (Hartwell Hardware) | HardwareRoute | HardwareRoute | 6 | 24.2 | 24.5 | – | – | – | 11.8 (L11 PW AnimalCare) |
| Wilson (Hartwell Hardware) | PressureWashing | PressureWashing | 8 | 3.0 | 2.8 | 6.0 | 7.8 | 7.8 | 1.0 (L11 course Logistics) |
| Becker (Harvest Foods) | DryGoodsRun | DryGoodsRun | 12 | – | – | – | 19.2 | 18.2 | 7.2 (L12 PW Landscaping) |
| Becker (Harvest Foods) | KitchenSupply | KitchenSupply | 12 | – | – | – | 17.2 | 23.0 | 6.8 (L12 PW Landscaping) |
| Becker (Harvest Foods) | StorefrontWindows | WindowCleaning | 11 | 98.8 | 92.0 | 92.8 | 53.2 | 52.8 | 26.5 (L12 PW AnimalCare) |
| Bennett (Westbridge Town Hall) | TownHallDocuments | TownHallDocuments | 11 | 72.2 | 75.8 | 76.2 | 21.2 | 25.8 | 7.5 (L12 PW Cleaning) |
| Bennett (Westbridge Town Hall) | TownHallLawn | GroundsMowing | 11 | 71.5 | 73.8 | 71.8 | 56.2 | 55.2 | 30.5 (L12 course AnimalCare) |
| Chen (Star Laundry) | GarmentCollection | GarmentCollection | 12 | – | – | – | 26.8 | 27.2 | 9.8 (L12 course AnimalCare) |
| Dawson (Westbridge Travel Center) | ForecourtWash | PressureWashing | 11 | 91.5 | 89.2 | 89.8 | 67.0 | 60.0 | 31.0 (L12 PW AnimalCare) |
| Delgado (Precision Auto Spa) | ExteriorDetail | CarWash | 11 | 93.8 | 92.0 | 92.8 | 64.0 | 65.5 | 32.0 (L12 PW AnimalCare) |
| Hayes (Junction Freight & Parcel) | ShopParcels | ShopParcels | 12 | – | – | – | 22.0 | 25.5 | 11.0 (L12 course AnimalCare) |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | FloorSweeping | 11 | 90.2 | 92.8 | 93.8 | 61.5 | 57.2 | 30.0 (L12 course AnimalCare) |
| Moretti (The Copper Spoon) | CateringDrop | CateringDrop | 12 | – | – | – | 27.2 | 24.2 | 11.5 (L12 course AnimalCare) |
| Ortiz (Westbridge Produce) | FrontageLeaves | LeafBlowing | 11 | 95.2 | 93.5 | 91.5 | 62.0 | 60.8 | 29.2 (L12 course AnimalCare) |
| Ortiz (Westbridge Produce) | MarketRestock | MarketRestock | 12 | – | – | – | 26.0 | 21.8 | 7.2 (L12 PW Cleaning) |
| Parker (Lakeside Event Rentals) | EventSetup | EventSetup | 12 | – | – | – | 59.5 | 64.5 | 29.8 (L12 PW AnimalCare) |
| Sawyer (Sawyer Lumber) | HartwellRestock | HartwellRestock | 12 | – | – | – | 23.0 | 22.0 | 9.2 (L12 course AnimalCare) |
| Sawyer (Sawyer Lumber) | YardCleanup | GroundsCleanup | 11 | 89.5 | 91.2 | 92.2 | 63.5 | 62.0 | 31.2 (L12 course AnimalCare) |
| Vasquez (Brightwater Linen) | LinenDelivery | LinenDelivery | 12 | – | – | – | 26.8 | 28.0 | 9.8 (L12 PW AnimalCare) |

## 6. The customer jobs that can't ring, and why (each base profile's settled save)

| Reason | L11 | L11 Julie's way | L11 no bike | L12 | L12 no bike |
|---|---|---|---|---|---|
| below the six-level window | 63 | 63 | 63 | 71 | 71 |
| can ring | 40 | 40 | 38 | 41 | 40 |
| job above the player's level | 9 | 9 | 9 | 0 | 0 |
| pending: its pay and XP wait for Julie | 8 | 8 | 8 | 8 | 8 |
| route: no cargo on the bike | 0 | 0 | 2 | 0 | 1 |

**Pending jobs rung** (Config/Jobs `pending`: their pay and XP wait for Julie): 0 of 116000 calls.

**Calls shown with the fallback** (Calls.widen: work from below the window comes back when the window has fewer than 3 different jobs free, or none of the focus skill's work): L11 PW AnimalCare 4000, L11 course AnimalCare 4000, L12 PW AnimalCare 4000, L12 course AnimalCare 4000.

- **L11 PW AnimalCare, from below the window:** Davis (Maplewood Apts 2A): DogWalking (Level 4, $100) 12.3%; Morgan (Maplewood Apts 1B): GroupDogWalk (Level 4, $125) 10.2%; Rivera (3 Birch Ct): GroupDogWalk (Level 4, $125) 10.1%; Alvarez (12 Oak Ln): GroupDogWalk (Level 4, $125) 10.0%; Davis (Maplewood Apts 2A): GroupDogWalk (Level 4, $125) 6.7%.
- **L11 course AnimalCare, from below the window:** Davis (Maplewood Apts 2A): DogWalking (Level 4, $100) 12.4%; Rivera (3 Birch Ct): GroupDogWalk (Level 4, $125) 10.9%; Alvarez (12 Oak Ln): GroupDogWalk (Level 4, $125) 10.2%; Morgan (Maplewood Apts 1B): GroupDogWalk (Level 4, $125) 10.2%; Davis (Maplewood Apts 2A): GroupDogWalk (Level 4, $125) 6.7%.
- **L12 PW AnimalCare, from below the window:** Davis (Maplewood Apts 2A): DogWalking (Level 4, $100) 12.4%; Rivera (3 Birch Ct): GroupDogWalk (Level 4, $125) 10.9%; Alvarez (12 Oak Ln): GroupDogWalk (Level 4, $125) 10.5%; Morgan (Maplewood Apts 1B): GroupDogWalk (Level 4, $125) 9.8%; Davis (Maplewood Apts 2A): GroupDogWalk (Level 4, $125) 6.3%.
- **L12 course AnimalCare, from below the window:** Davis (Maplewood Apts 2A): DogWalking (Level 4, $100) 12.7%; Morgan (Maplewood Apts 1B): GroupDogWalk (Level 4, $125) 10.6%; Alvarez (12 Oak Ln): GroupDogWalk (Level 4, $125) 10.1%; Rivera (3 Birch Ct): GroupDogWalk (Level 4, $125) 10.1%; Davis (Maplewood Apts 2A): GroupDogWalk (Level 4, $125) 6.7%.

