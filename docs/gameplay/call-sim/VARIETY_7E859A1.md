# Call variety at Levels 11 and 12: rules at 7e859a1

Source: 7e859a1 (HEAD 7e859a1). Version 6 window on: true. 4000 calls a profile, 29 profiles: 116000 calls in all. Julie's directive, 2026-12-20, section 7.

**How:** QA's call simulator (tools/call-sim) runs the game's own CallService, Calls, MessageService and configs at this commit on a simulated clock, one player, with fixed seeds. "Eligible" is what CallService.offersFor offers on that profile's settled save (QA's reasons agree with it); "never offered" is an eligible customer and job that didn't ring once in the profile's calls. The six-level window and Julie's R11p rule are as built.

## 1. Each profile

| Profile | Westbridge | Maplewood | Jobs offered (of eligible) | Customer–job pairs offered (of eligible) | Eligible, never offered | Same job as the call before | Same customer as the call before | Job seen in the 5 calls before | Busiest customer (share of all calls) | Focus skill's share (without the focus) | From below the window (the fallback) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| L11 | 70.6% | 29.4% | 27 of 27 | 46 of 48 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 0.3% | 0.0% | 3.1% | Bennett (Westbridge Town Hall) 16.5% | – | none |
| L11 no bike | 69.5% | 30.6% | 25 of 25 | 44 of 46 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 0.4% | 0.0% | 5.8% | Bennett (Westbridge Town Hall) 16.6% | – | none |
| L11 Julie's way | 69.8% | 30.2% | 27 of 27 | 47 of 48 | Foster (Maplewood Park): PressureWashing | 0.2% | 0.0% | 4.0% | Bennett (Westbridge Town Hall) 17.1% | – | none |
| L11 PW Landscaping | 67.9% | 32.1% | 27 of 27 | 47 of 48 | Collins (Community Center): PressureWashing | 0.5% | 0.0% | 5.0% | Bennett (Westbridge Town Hall) 17.9% | Landscaping 51% (32%) | none |
| L11 PW PropertyMaintenance | 57.8% | 42.2% | 27 of 27 | 47 of 48 | Collins (Community Center): PressureWashing | 1.3% | 0.0% | 13.9% | Becker (Harvest Foods) 13.1% | PropertyMaintenance 49% (24%) | none |
| L11 PW Cleaning | 69.2% | 30.8% | 27 of 27 | 45 of 48 | Alvarez (12 Oak Ln): PressureWashing, Collins (Community Center): PressureWashing, Grant (7 Birch Ct): PressureWashing | 0.4% | 0.0% | 6.0% | Bennett (Westbridge Town Hall) 15.3% | Cleaning 50% (51%) | none |
| L11 PW AutomotiveCare | 80.2% | 19.8% | 27 of 27 | 46 of 48 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 0.0% | 0.0% | 32.3% | Delgado (Precision Auto Spa) 33.3% | AutomotiveCare 33% (5%) | none |
| L11 PW AnimalCare | 35.6% | 64.4% | 27 of 27 | 46 of 48 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 7.1% | 0.0% | 39.3% | Davis (Maplewood Apts 2A) 19.8% | AnimalCare 49% (0%) | 49.4% |
| L11 PW Logistics | 51.5% | 48.5% | 27 of 27 | 46 of 48 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 0.5% | 0.6% | 31.5% | Bennett (Westbridge Town Hall) 22.3% | Logistics 51% (9%) | none |
| L11 course Landscaping | 69.2% | 30.8% | 27 of 27 | 47 of 48 | Collins (Community Center): PressureWashing | 0.2% | 0.0% | 4.9% | Bennett (Westbridge Town Hall) 18.3% | Landscaping 49% (32%) | none |
| L11 course PropertyMaintenance | 58.1% | 41.9% | 27 of 27 | 47 of 48 | Collins (Community Center): PressureWashing | 1.8% | 0.0% | 14.3% | Ortiz (Westbridge Produce) 13.2% | PropertyMaintenance 50% (24%) | none |
| L11 course Cleaning | 71.3% | 28.7% | 27 of 27 | 45 of 48 | Alvarez (12 Oak Ln): PressureWashing, Collins (Community Center): PressureWashing, Grant (7 Birch Ct): PressureWashing | 0.4% | 0.0% | 5.1% | Bennett (Westbridge Town Hall) 14.8% | Cleaning 50% (51%) | none |
| L11 course AutomotiveCare | 79.7% | 20.3% | 27 of 27 | 46 of 48 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 0.1% | 0.0% | 32.3% | Delgado (Precision Auto Spa) 32.7% | AutomotiveCare 33% (5%) | none |
| L11 course AnimalCare | 33.9% | 66.1% | 27 of 27 | 46 of 48 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 7.4% | 0.0% | 39.8% | Davis (Maplewood Apts 2A) 19.6% | AnimalCare 50% (0%) | 50.4% |
| L11 course Logistics | 50.6% | 49.4% | 27 of 27 | 46 of 48 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 0.5% | 0.3% | 30.8% | Bennett (Westbridge Town Hall) 21.7% | Logistics 50% (9%) | none |
| L12 | 69.7% | 30.4% | 31 of 31 | 47 of 49 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 0.6% | 0.0% | 6.0% | Ortiz (Westbridge Produce) 11.2% | – | none |
| L12 no bike | 70.0% | 30.1% | 30 of 30 | 46 of 48 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 0.7% | 0.0% | 7.7% | Ortiz (Westbridge Produce) 12.2% | – | none |
| L12 PW Landscaping | 70.0% | 30.0% | 31 of 31 | 47 of 49 | Grant (7 Birch Ct): PressureWashing, Russo (Maple Market): PressureWashing | 0.9% | 0.0% | 8.0% | Bennett (Westbridge Town Hall) 15.3% | Landscaping 50% (26%) | none |
| L12 PW PropertyMaintenance | 68.5% | 31.5% | 31 of 31 | 49 of 49 | none | 1.3% | 0.0% | 12.7% | Becker (Harvest Foods) 13.9% | PropertyMaintenance 51% (24%) | none |
| L12 PW Cleaning | 69.3% | 30.7% | 31 of 31 | 47 of 49 | Alvarez (12 Oak Ln): PressureWashing, Grant (7 Birch Ct): PressureWashing | 1.2% | 0.0% | 8.6% | Becker (Harvest Foods) 12.6% | Cleaning 51% (38%) | none |
| L12 PW AutomotiveCare | 79.6% | 20.4% | 31 of 31 | 47 of 49 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 0.3% | 0.0% | 33.5% | Delgado (Precision Auto Spa) 32.9% | AutomotiveCare 33% (3%) | none |
| L12 PW AnimalCare | 36.0% | 64.0% | 31 of 31 | 47 of 49 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing | 6.5% | 0.0% | 39.4% | Davis (Maplewood Apts 2A) 19.9% | AnimalCare 50% (0%) | 49.9% |
| L12 PW Logistics | 71.9% | 28.1% | 31 of 31 | 48 of 49 | Collins (Community Center): PressureWashing | 0.2% | 0.0% | 8.6% | Becker (Harvest Foods) 15.2% | Logistics 50% (23%) | none |
| L12 course Landscaping | 70.5% | 29.5% | 31 of 31 | 47 of 49 | Grant (7 Birch Ct): PressureWashing, Russo (Maple Market): PressureWashing | 1.1% | 0.0% | 8.6% | Bennett (Westbridge Town Hall) 16.0% | Landscaping 52% (26%) | none |
| L12 course PropertyMaintenance | 66.5% | 33.5% | 31 of 31 | 49 of 49 | none | 1.1% | 0.0% | 12.1% | Becker (Harvest Foods) 14.3% | PropertyMaintenance 49% (24%) | none |
| L12 course Cleaning | 69.4% | 30.6% | 31 of 31 | 47 of 49 | Alvarez (12 Oak Ln): PressureWashing, Grant (7 Birch Ct): PressureWashing | 1.0% | 0.0% | 8.1% | Becker (Harvest Foods) 13.0% | Cleaning 49% (38%) | none |
| L12 course AutomotiveCare | 79.5% | 20.5% | 31 of 31 | 46 of 49 | Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing, Russo (Maple Market): PressureWashing | 0.1% | 0.0% | 32.6% | Delgado (Precision Auto Spa) 32.3% | AutomotiveCare 32% (3%) | none |
| L12 course AnimalCare | 34.0% | 66.0% | 31 of 31 | 48 of 49 | Collins (Community Center): PressureWashing | 6.8% | 0.0% | 40.3% | Davis (Maplewood Apts 2A) 19.4% | AnimalCare 50% (0%) | 50.2% |
| L12 course Logistics | 71.5% | 28.5% | 31 of 31 | 47 of 49 | Foster (Maplewood Park): PressureWashing, Grant (7 Birch Ct): PressureWashing | 0.1% | 0.0% | 9.3% | Becker (Harvest Foods) 15.3% | Logistics 50% (23%) | none |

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
| CenterGardening | Maplewood | 1.3% | 1.5% | 1.5% | 4.1% | 4.0% |
| FencePainting | Maplewood | 4.5% | 4.5% | 5.8% | 5.9% | 7.3% |
| GroundsGardening | Maplewood | 1.4% | 1.6% | 1.6% | 0.0% | 0.0% |
| HardwareRoute | Maplewood | 2.2% | 2.3% | 0.0% | 0.0% | 0.0% |
| HomeCleaning | Maplewood | 4.5% | 4.4% | 5.7% | 5.9% | 7.2% |
| HouseCleaning | Maplewood | 4.5% | 4.5% | 5.8% | 0.0% | 0.0% |
| MixedRoute | Maplewood | 2.2% | 2.2% | 0.0% | 4.2% | 0.0% |
| GroundsMowing | both | 5.5% | 5.8% | 5.7% | 7.3% | 7.4% |
| LeafBlowing | both | 23.5% | 23.4% | 23.2% | 15.0% | 15.5% |
| PressureWashing | both | 13.5% | 13.3% | 14.6% | 12.2% | 13.8% |
| WindowCleaning | both | 5.8% | 5.9% | 5.9% | 2.5% | 2.6% |
| CarWash | Westbridge | 4.5% | 4.4% | 4.4% | 3.3% | 3.3% |
| CateringDrop | Westbridge | 0.0% | 0.0% | 0.0% | 2.6% | 2.4% |
| DryGoodsRun | Westbridge | 0.0% | 0.0% | 0.0% | 1.8% | 1.7% |
| EventSetup | Westbridge | 0.0% | 0.0% | 0.0% | 3.3% | 3.3% |
| FloorSweeping | Westbridge | 17.6% | 17.4% | 17.4% | 11.7% | 12.2% |
| GarmentCollection | Westbridge | 0.0% | 0.0% | 0.0% | 2.6% | 2.4% |
| GroundsCleanup | Westbridge | 4.5% | 4.4% | 4.4% | 3.3% | 3.3% |
| HartwellRestock | Westbridge | 0.0% | 0.0% | 0.0% | 2.6% | 2.4% |
| KitchenSupply | Westbridge | 0.0% | 0.0% | 0.0% | 1.8% | 1.7% |
| LinenDelivery | Westbridge | 0.0% | 0.0% | 0.0% | 2.6% | 2.5% |
| MarketRestock | Westbridge | 0.0% | 0.0% | 0.0% | 2.3% | 2.4% |
| ShopParcels | Westbridge | 0.0% | 0.0% | 0.0% | 2.6% | 2.4% |
| TownHallDocuments | Westbridge | 4.1% | 4.3% | 4.2% | 2.2% | 2.1% |
| **Westbridge, all** | | 70.6% | 69.8% | 69.5% | 69.7% | 70.0% |
| **Maplewood, all** | | 29.4% | 30.2% | 30.6% | 30.4% | 30.1% |

A mechanic is the job's `like` in Config/Jobs (the work it reuses), or the job itself.

## 3. By unlock level (the level each customer's job is offered from; share of all calls)

| Offered from level | L11 | L11 Julie's way | L11 no bike | L12 | L12 no bike |
|---|---|---|---|---|---|
| 4 | – | – | – | – | – |
| 6 | 10.9% (8) | 11.5% (8) | 10.3% (7) | – | – |
| 7 | 6.0% (6) | 6.1% (6) | 7.2% (6) | 10.3% (6) | 11.6% (6) |
| 8 | 4.5% (14) | 4.5% (14) | 5.8% (14) | 5.9% (14) | 7.3% (14) |
| 9 | 5.9% (3) | 5.9% (3) | 7.2% (3) | 9.9% (3) | 11.2% (3) |
| 10 | 2.2% (1) | 2.2% (1) | – | 4.2% (1) | – |
| 11 | 70.6% (16) | 69.8% (16) | 69.5% (16) | 47.2% (16) | 48.7% (16) |
| 12 | – | – | – | 22.4% (9) | 21.2% (9) |

In brackets: the customer–job pairs eligible from that level. The six-level window keeps the earlier levels' work.

## 4. By customer (share of their district's calls, and against their district's average customer)

| Customer | District | L11 | L11 Julie's way | L11 no bike | L12 | L12 no bike |
|---|---|---|---|---|---|---|
| Alvarez (12 Oak Ln) | Maplewood | 10.8%, 1.73× | 12.1%, 1.94× | 11.2%, 1.79× | 15.2%, 2.12× | 14.4%, 2.01× |
| Brooks (18 Oak Ln) | Maplewood | 5.5%, 0.88× | 5.5%, 0.87× | 8.8%, 1.41× | 9.1%, 1.27× | 11.7%, 1.64× |
| Collins (Community Center) | Maplewood | 12.0%, 1.92× | 12.6%, 2.01× | 12.2%, 1.95× | 13.7%, 1.91× | 13.4%, 1.88× |
| Cooper (Spoke & Pedal) | Maplewood | 1.5%, 0.24× | 2.3%, 0.37× | 1.8%, 0.29× | 2.1%, 0.29× | 2.4%, 0.34× |
| Davis (Maplewood Apts 2A) | Maplewood | 7.7%, 1.24× | 7.2%, 1.15× | 9.3%, 1.49× | – | – |
| Foster (Maplewood Park) | Maplewood | 11.1%, 1.78× | 13.1%, 2.09× | 12.4%, 1.99× | 14.3%, 2.00× | 14.3%, 2.00× |
| Grant (7 Birch Ct) | Maplewood | 12.7%, 2.04× | 10.8%, 1.72× | 12.3%, 1.96× | 12.5%, 1.75× | 13.1%, 1.84× |
| Harper (Threads) | Maplewood | 1.5%, 0.24× | 2.0%, 0.32× | 2.0%, 0.31× | 1.7%, 0.24× | 2.5%, 0.35× |
| Henderson (16 Oak Ln) | Maplewood | 1.4%, 0.22× | 0.9%, 0.15× | 1.9%, 0.30× | 1.3%, 0.18× | 2.4%, 0.34× |
| Kim (9 Birch Ct) | Maplewood | 1.1%, 0.18× | 1.7%, 0.27× | 2.1%, 0.34× | 1.8%, 0.25× | 3.1%, 0.43× |
| Nguyen (5 Birch Ct) | Maplewood | 6.7%, 1.07× | 6.0%, 0.95× | 8.3%, 1.34× | 7.9%, 1.11× | 12.2%, 1.71× |
| Priya (14 Oak Ln) | Maplewood | 1.4%, 0.23× | 0.7%, 0.12× | 1.8%, 0.29× | 1.7%, 0.24× | 2.4%, 0.34× |
| Reed (Maplewood Apts 2B) | Maplewood | 7.7%, 1.24× | 7.7%, 1.23× | 9.7%, 1.55× | – | – |
| Rivera (3 Birch Ct) | Maplewood | 1.2%, 0.19× | 1.0%, 0.16× | 2.7%, 0.43× | 2.8%, 0.39× | 2.6%, 0.36× |
| Russo (Maple Market) | Maplewood | 8.8%, 1.41× | 8.0%, 1.29× | 1.2%, 0.20× | 13.9%, 1.95× | 2.3%, 0.33× |
| Wilson (Hartwell Hardware) | Maplewood | 8.7%, 1.39× | 8.5%, 1.35× | 2.2%, 0.35× | 2.1%, 0.29× | 3.1%, 0.43× |
| Becker (Harvest Foods) | Westbridge | 19.2%, 1.34× | 18.8%, 1.32× | 19.0%, 1.33× | 15.9%, 1.75× | 16.2%, 1.78× |
| Bennett (Westbridge Town Hall) | Westbridge | 23.4%, 1.64× | 24.5%, 1.72× | 23.9%, 1.68× | 15.8%, 1.73× | 16.0%, 1.76× |
| Chen (Star Laundry) | Westbridge | – | – | – | 3.8%, 0.42× | 3.5%, 0.38× |
| Dawson (Westbridge Travel Center) | Westbridge | 6.4%, 0.45× | 6.3%, 0.44× | 6.3%, 0.44× | 4.8%, 0.53× | 4.7%, 0.52× |
| Delgado (Precision Auto Spa) | Westbridge | 6.4%, 0.45× | 6.3%, 0.44× | 6.4%, 0.45× | 4.7%, 0.52× | 4.8%, 0.52× |
| Hayes (Junction Freight & Parcel) | Westbridge | 12.8%, 0.90× | 12.6%, 0.88× | 12.6%, 0.88× | 13.4%, 1.47× | 12.8%, 1.41× |
| Moretti (The Copper Spoon) | Westbridge | – | – | – | 3.8%, 0.41× | 3.5%, 0.38× |
| Ortiz (Westbridge Produce) | Westbridge | 19.1%, 1.33× | 18.9%, 1.32× | 19.0%, 1.33× | 16.2%, 1.78× | 17.5%, 1.92× |
| Parker (Lakeside Event Rentals) | Westbridge | – | – | – | 4.7%, 0.52× | 4.7%, 0.52× |
| Sawyer (Sawyer Lumber) | Westbridge | 12.8%, 0.90× | 12.6%, 0.88× | 12.7%, 0.89× | 13.2%, 1.45× | 12.9%, 1.42× |
| Vasquez (Brightwater Linen) | Westbridge | – | – | – | 3.8%, 0.42× | 3.5%, 0.39× |

"–": not eligible on that profile (level, window or cargo).

## 5. By customer and job (calls per 1,000)

| Customer | Job | Mechanic | Offered from level | L11 | L11 Julie's way | L11 no bike | L12 | L12 no bike | Fewest in a focus profile (which) |
|---|---|---|---|---|---|---|---|---|---|
| Alvarez (12 Oak Ln) | FencePainting | FencePainting | 7 | 7.8 | 11.0 | 6.2 | 10.8 | 5.0 | 0.5 (L12 course Landscaping) |
| Alvarez (12 Oak Ln) | HomeCleaning | HomeCleaning | 9 | 20.8 | 23.0 | 27.5 | 31.8 | 37.0 | 9.2 (L11 PW AnimalCare) |
| Alvarez (12 Oak Ln) | PressureWashing | PressureWashing | 8 | 3.2 | 2.5 | 0.5 | 3.5 | 1.2 | 0.0 (L11 PW Cleaning) |
| Brooks (18 Oak Ln) | FencePainting | FencePainting | 7 | 12.2 | 13.0 | 22.8 | 21.2 | 31.2 | 6.2 (L11 PW AnimalCare) |
| Brooks (18 Oak Ln) | PressureWashing | PressureWashing | 8 | 4.0 | 3.5 | 4.2 | 6.2 | 4.0 | 0.5 (L12 PW PropertyMaintenance) |
| Collins (Community Center) | CenterGardening | CenterGardening | 9 | 13.2 | 14.8 | 14.8 | 40.8 | 39.8 | 7.5 (L11 PW Logistics) |
| Collins (Community Center) | GroundsGardening | GroundsGardening | 6 | 2.5 | 3.0 | 3.0 | – | – | 1.2 (L11 PW AutomotiveCare) |
| Collins (Community Center) | GroundsMowing | GroundsMowing | 7 | 3.5 | 2.0 | 1.8 | 0.8 | 0.5 | 0.5 (L12 PW AutomotiveCare) |
| Collins (Community Center) | LeafBlowing | LeafBlowing | 6 | 3.0 | 2.8 | 3.0 | – | – | 0.2 (L11 PW AutomotiveCare) |
| Collins (Community Center) | PressureWashing | PressureWashing | 8 | 0.0 | 0.2 | 0.0 | 0.0 | 0.0 | 0.0 (L11 PW Landscaping) |
| Collins (Community Center) | WindowCleaning | WindowCleaning | 6 | 13.0 | 15.2 | 14.8 | – | – | 7.8 (L11 PW AnimalCare) |
| Cooper (Spoke & Pedal) | PressureWashing | PressureWashing | 8 | 4.5 | 7.0 | 5.5 | 6.2 | 7.2 | 1.5 (L11 course AutomotiveCare) |
| Davis (Maplewood Apts 2A) | HouseCleaning | HouseCleaning | 6 | 22.8 | 21.8 | 28.5 | – | – | 8.8 (L11 PW AnimalCare) |
| Foster (Maplewood Park) | GroundsGardening | GroundsGardening | 6 | 11.5 | 13.0 | 12.5 | – | – | 5.5 (L11 course AnimalCare) |
| Foster (Maplewood Park) | GroundsMowing | GroundsMowing | 7 | 10.5 | 13.8 | 13.2 | 43.2 | 43.0 | 5.5 (L11 PW Logistics) |
| Foster (Maplewood Park) | LeafBlowing | LeafBlowing | 6 | 10.8 | 12.8 | 12.2 | – | – | 6.2 (L11 course Logistics) |
| Foster (Maplewood Park) | PressureWashing | PressureWashing | 8 | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 (L11 PW AutomotiveCare) |
| Grant (7 Birch Ct) | FencePainting | FencePainting | 7 | 10.5 | 7.8 | 5.8 | 9.0 | 4.0 | 0.8 (L12 course Landscaping) |
| Grant (7 Birch Ct) | HomeCleaning | HomeCleaning | 9 | 24.8 | 21.2 | 29.5 | 27.0 | 34.8 | 12.8 (L11 PW AnimalCare) |
| Grant (7 Birch Ct) | PressureWashing | PressureWashing | 8 | 2.2 | 3.5 | 2.2 | 2.0 | 0.8 | 0.0 (L11 PW Cleaning) |
| Harper (Threads) | PressureWashing | PressureWashing | 8 | 4.5 | 6.0 | 6.0 | 5.2 | 7.5 | 2.0 (L11 PW Landscaping) |
| Henderson (16 Oak Ln) | PressureWashing | PressureWashing | 8 | 4.0 | 2.8 | 5.8 | 4.0 | 7.2 | 1.5 (L11 course Landscaping) |
| Kim (9 Birch Ct) | PressureWashing | PressureWashing | 8 | 3.2 | 5.0 | 6.5 | 5.5 | 9.2 | 1.0 (L11 course Landscaping) |
| Nguyen (5 Birch Ct) | FencePainting | FencePainting | 7 | 15.0 | 13.5 | 22.8 | 18.0 | 32.5 | 7.8 (L11 PW AutomotiveCare) |
| Nguyen (5 Birch Ct) | PressureWashing | PressureWashing | 8 | 4.8 | 4.5 | 2.8 | 6.0 | 4.2 | 0.2 (L12 PW Landscaping) |
| Priya (14 Oak Ln) | PressureWashing | PressureWashing | 8 | 4.2 | 2.2 | 5.5 | 5.2 | 7.2 | 0.5 (L11 PW AnimalCare) |
| Reed (Maplewood Apts 2B) | HouseCleaning | HouseCleaning | 6 | 22.8 | 23.2 | 29.5 | – | – | 10.2 (L11 PW Logistics) |
| Rivera (3 Birch Ct) | PressureWashing | PressureWashing | 8 | 3.5 | 3.0 | 8.2 | 8.5 | 7.8 | 1.5 (L11 PW AutomotiveCare) |
| Russo (Maple Market) | MixedRoute | MixedRoute | 10 | 22.0 | 22.0 | – | 42.0 | – | 9.8 (L11 course AnimalCare) |
| Russo (Maple Market) | PressureWashing | PressureWashing | 8 | 4.0 | 2.2 | 3.8 | 0.2 | 7.0 | 0.0 (L12 PW Landscaping) |
| Wilson (Hartwell Hardware) | HardwareRoute | HardwareRoute | 6 | 22.5 | 23.0 | – | – | – | 11.5 (L11 course PropertyMaintenance) |
| Wilson (Hartwell Hardware) | PressureWashing | PressureWashing | 8 | 3.0 | 2.5 | 6.8 | 6.2 | 9.2 | 1.0 (L11 PW Logistics) |
| Becker (Harvest Foods) | DryGoodsRun | DryGoodsRun | 12 | – | – | – | 18.0 | 17.2 | 6.5 (L12 PW Landscaping) |
| Becker (Harvest Foods) | HarvestAisleSweep | FloorSweeping | 11 | 45.2 | 43.8 | 44.2 | 24.8 | 26.2 | 12.5 (L12 course AnimalCare) |
| Becker (Harvest Foods) | HarvestStripLeaves | LeafBlowing | 11 | 45.0 | 44.0 | 44.0 | 25.0 | 25.8 | 12.5 (L12 course AnimalCare) |
| Becker (Harvest Foods) | KitchenSupply | KitchenSupply | 12 | – | – | – | 18.0 | 17.2 | 6.5 (L12 PW Landscaping) |
| Becker (Harvest Foods) | StorefrontWindows | WindowCleaning | 11 | 45.0 | 43.5 | 44.0 | 24.8 | 26.5 | 12.5 (L12 course AnimalCare) |
| Bennett (Westbridge Town Hall) | TownHallDocuments | TownHallDocuments | 11 | 41.2 | 42.8 | 41.5 | 22.5 | 21.5 | 10.8 (L12 course Cleaning) |
| Bennett (Westbridge Town Hall) | TownHallForecourtLeaves | LeafBlowing | 11 | 41.2 | 43.0 | 41.5 | 29.2 | 30.2 | 15.0 (L12 PW AnimalCare) |
| Bennett (Westbridge Town Hall) | TownHallLawn | GroundsMowing | 11 | 41.5 | 42.8 | 41.5 | 29.0 | 30.2 | 15.0 (L12 course AnimalCare) |
| Bennett (Westbridge Town Hall) | TownHallSweep | FloorSweeping | 11 | 41.0 | 42.8 | 41.8 | 29.0 | 30.0 | 14.8 (L12 PW AnimalCare) |
| Chen (Star Laundry) | GarmentCollection | GarmentCollection | 12 | – | – | – | 26.5 | 24.2 | 12.0 (L12 course PropertyMaintenance) |
| Dawson (Westbridge Travel Center) | ForecourtWash | PressureWashing | 11 | 45.2 | 44.0 | 44.0 | 33.5 | 33.0 | 15.8 (L12 course AnimalCare) |
| Delgado (Precision Auto Spa) | ExteriorDetail | CarWash | 11 | 45.2 | 43.8 | 44.2 | 33.0 | 33.2 | 16.0 (L12 course AnimalCare) |
| Hayes (Junction Freight & Parcel) | JunctionForecourtLeaves | LeafBlowing | 11 | 45.0 | 44.0 | 43.5 | 33.2 | 32.8 | 16.0 (L12 course AnimalCare) |
| Hayes (Junction Freight & Parcel) | ShopParcels | ShopParcels | 12 | – | – | – | 26.5 | 24.0 | 11.8 (L12 course AnimalCare) |
| Hayes (Junction Freight & Parcel) | WarehouseSweep | FloorSweeping | 11 | 45.2 | 44.0 | 43.8 | 33.2 | 33.0 | 15.8 (L12 course AnimalCare) |
| Moretti (The Copper Spoon) | CateringDrop | CateringDrop | 12 | – | – | – | 26.2 | 24.2 | 11.5 (L12 course AnimalCare) |
| Ortiz (Westbridge Produce) | FrontageLeaves | LeafBlowing | 11 | 44.8 | 43.8 | 44.0 | 29.8 | 33.0 | 15.5 (L12 PW AnimalCare) |
| Ortiz (Westbridge Produce) | MarketRestock | MarketRestock | 12 | – | – | – | 23.2 | 23.8 | 9.0 (L12 course Landscaping) |
| Ortiz (Westbridge Produce) | ProduceForecourtWash | PressureWashing | 11 | 44.8 | 44.0 | 44.2 | 30.0 | 32.8 | 15.2 (L12 PW AnimalCare) |
| Ortiz (Westbridge Produce) | ProduceRackSweep | FloorSweeping | 11 | 45.0 | 44.0 | 44.0 | 29.5 | 32.8 | 15.2 (L12 PW AnimalCare) |
| Parker (Lakeside Event Rentals) | EventSetup | EventSetup | 12 | – | – | – | 33.0 | 33.0 | 16.0 (L12 course AnimalCare) |
| Sawyer (Sawyer Lumber) | HartwellRestock | HartwellRestock | 12 | – | – | – | 26.0 | 24.2 | 11.8 (L12 course AnimalCare) |
| Sawyer (Sawyer Lumber) | SawyerForecourtLeaves | LeafBlowing | 11 | 45.2 | 44.0 | 44.2 | 33.0 | 33.0 | 15.8 (L12 course AnimalCare) |
| Sawyer (Sawyer Lumber) | YardCleanup | GroundsCleanup | 11 | 45.0 | 44.2 | 44.0 | 33.0 | 33.0 | 16.2 (L12 course AnimalCare) |
| Vasquez (Brightwater Linen) | LinenDelivery | LinenDelivery | 12 | – | – | – | 26.5 | 24.5 | 12.0 (L12 course AnimalCare) |

## 6. The customer jobs that can't ring, and why (each base profile's settled save)

| Reason | L11 | L11 Julie's way | L11 no bike | L12 | L12 no bike |
|---|---|---|---|---|---|
| below the six-level window | 63 | 63 | 63 | 71 | 71 |
| can ring | 48 | 48 | 46 | 49 | 48 |
| job above the player's level | 9 | 9 | 9 | 0 | 0 |
| route: no cargo on the bike | 0 | 0 | 2 | 0 | 1 |

**Pending jobs rung** (Config/Jobs `pending`: their pay and XP wait for Julie): 0 of 116000 calls.

**Calls shown with the fallback** (Calls.widen: work from below the window comes back when the window has fewer than 3 different jobs free, or none of the focus skill's work): L11 PW AnimalCare 4000, L11 course AnimalCare 4000, L12 PW AnimalCare 4000, L12 course AnimalCare 4000.

- **L11 PW AnimalCare, from below the window:** Davis (Maplewood Apts 2A): DogWalking (Level 4, $100) 18.9%; Alvarez (12 Oak Ln): GroupDogWalk (Level 4, $125) 10.3%; Rivera (3 Birch Ct): GroupDogWalk (Level 4, $125) 10.1%; Morgan (Maplewood Apts 1B): GroupDogWalk (Level 4, $125) 10.1%; Davis (Maplewood Apts 2A): GroupDogWalk (Level 4, $125) 0.0%.
- **L11 course AnimalCare, from below the window:** Davis (Maplewood Apts 2A): DogWalking (Level 4, $100) 18.7%; Rivera (3 Birch Ct): GroupDogWalk (Level 4, $125) 10.9%; Alvarez (12 Oak Ln): GroupDogWalk (Level 4, $125) 10.5%; Morgan (Maplewood Apts 1B): GroupDogWalk (Level 4, $125) 10.3%.
- **L12 PW AnimalCare, from below the window:** Davis (Maplewood Apts 2A): DogWalking (Level 4, $100) 19.9%; Rivera (3 Birch Ct): GroupDogWalk (Level 4, $125) 10.3%; Alvarez (12 Oak Ln): GroupDogWalk (Level 4, $125) 9.9%; Morgan (Maplewood Apts 1B): GroupDogWalk (Level 4, $125) 9.8%; Davis (Maplewood Apts 2A): GroupDogWalk (Level 4, $125) 0.0%.
- **L12 course AnimalCare, from below the window:** Davis (Maplewood Apts 2A): DogWalking (Level 4, $100) 19.3%; Morgan (Maplewood Apts 1B): GroupDogWalk (Level 4, $125) 10.3%; Alvarez (12 Oak Ln): GroupDogWalk (Level 4, $125) 10.3%; Rivera (3 Birch Ct): GroupDogWalk (Level 4, $125) 10.2%; Davis (Maplewood Apts 2A): GroupDogWalk (Level 4, $125) 0.0%.

