# Call selection audit at Levels 11 and 12: rules at 7e859a1

Source: 7e859a1 (HEAD 7e859a1). Version 6 window on: true. Each profile: one run of 4000 calls, and 300 sessions of 50 calls. Julie's Level 11 and 12 live playtest (2026-12-20), section 9.

**How:** QA's call simulator (tools/call-sim) runs the game's own CallService, Calls, MessageService and configs at this commit on a simulated clock, one player, fixed seeds. "Eligible" is what CallService.offersFor offers on the profile's settled save. A "target" is the work site the call sends the player to.

## 1. The profiles

- **A1:** Level 11, just reached (Westbridge's introductions start now), accepts every call.
- **A2:** Level 11, just reached, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined).
- **A3:** Level 11, just reached, Preferred Work Animal Care (a skill with no Westbridge work).
- **A4:** Level 11, settled (every Level 11 customer met), accepts every call.
- **A5:** Level 11, settled, Preferred Work Animal Care.
- **A6:** Level 12, just reached (Level 11's customers met, Level 12's introductions start now), accepts every call.
- **A7:** Level 12, settled (everyone met), accepts every call.
- **A8:** Level 12, settled, answered as Julie did.
- **A9:** Level 12, settled, Preferred Work Automotive Care.

## 2. District distribution and variety (4000 calls a profile)

| Profile | Westbridge | Maplewood | From below the six-level window | Jobs offered (of eligible) | Customer–job assignments offered (of eligible) | Westbridge jobs eligible (with the Preferred Work skill) | Calls an hour |
|---|---|---|---|---|---|---|---|
| A1 | 69.9% | 30.1% | 0.0% | 27 of 27 | 46 of 48 | 16 | 17 |
| A2 | 70.7% | 29.3% | 0.0% | 27 of 27 | 46 of 48 | 16 | 23 |
| A3 | 35.5% | 64.5% | 50.2% | 27 of 27 | 46 of 48 | 16 (0) | 17 |
| A4 | 70.5% | 29.6% | 0.0% | 27 of 27 | 46 of 48 | 16 | 17 |
| A5 | 35.7% | 64.3% | 49.5% | 27 of 27 | 46 of 48 | 16 (0) | 17 |
| A6 | 69.9% | 30.1% | 0.0% | 31 of 31 | 47 of 49 | 25 | 16 |
| A7 | 68.8% | 31.1% | 0.0% | 31 of 31 | 47 of 49 | 25 | 16 |
| A8 | 69.9% | 30.1% | 0.0% | 31 of 31 | 46 of 49 | 25 | 22 |
| A9 | 80.8% | 19.2% | 0.0% | 31 of 31 | 46 of 49 | 25 (1) | 16 |

## 3. Assignment and customer frequency

| Profile | Most-offered Westbridge job (share of Westbridge calls) | Least-offered Westbridge job | Busiest customer (share of all calls) | Second | Mr. Delgado (share of all calls) |
|---|---|---|---|---|---|
| A1 | ExteriorDetail 6.3% | TownHallForecourtLeaves 6.1% | Bennett (Westbridge Town Hall) 17.2% | Becker (Harvest Foods) 13.2% | 4.4% |
| A2 | ExteriorDetail 6.4% | TownHallSweep 5.9% | Bennett (Westbridge Town Hall) 16.9% | Ortiz (Westbridge Produce) 13.4% | 4.5% |
| A3 | StorefrontWindows 6.3% | WarehouseSweep 6.2% | Davis (Maplewood Apts 2A) 19.9% | Alvarez (12 Oak Ln) 11.4% | 2.2% |
| A4 | WarehouseSweep 6.4% | TownHallSweep 6.0% | Bennett (Westbridge Town Hall) 16.9% | Ortiz (Westbridge Produce) 13.3% | 4.5% |
| A5 | ExteriorDetail 6.4% | TownHallSweep 6.2% | Davis (Maplewood Apts 2A) 20.5% | Alvarez (12 Oak Ln) 11.4% | 2.3% |
| A6 | EventSetup 4.7% | KitchenSupply 2.6% | Ortiz (Westbridge Produce) 11.7% | Becker (Harvest Foods) 11.1% | 3.3% |
| A7 | EventSetup 4.8% | KitchenSupply 2.6% | Ortiz (Westbridge Produce) 11.2% | Becker (Harvest Foods) 11.0% | 3.3% |
| A8 | EventSetup 4.8% | KitchenSupply 2.4% | Bennett (Westbridge Town Hall) 11.7% | Ortiz (Westbridge Produce) 11.3% | 3.3% |
| A9 | ExteriorDetail 40.4% | KitchenSupply 1.7% | Delgado (Precision Auto Spa) 32.6% | Becker (Harvest Foods) 9.0% | 32.6% |

## 4. Repeats and targets

| Profile | Same job as the call before | Same customer as the call before | Same job with one call between | Same customer with one call between | Job seen in the 5 calls before | Same target (work site) in the 5 calls before | Mr. Delgado with one call between (share of his calls) |
|---|---|---|---|---|---|---|---|
| A1 | 0.4% | 0.0% | 0.8% | 6.5% | 4.2% | 1.8% | 0.0% |
| A2 | 0.3% | 0.0% | 0.8% | 7.0% | 4.1% | 2.1% | 0.6% |
| A3 | 7.4% | 0.0% | 14.1% | 6.5% | 39.4% | 19.4% | 0.0% |
| A4 | 0.2% | 0.0% | 0.7% | 6.4% | 3.3% | 1.6% | 0.0% |
| A5 | 6.6% | 0.0% | 13.4% | 7.0% | 38.9% | 19.8% | 0.0% |
| A6 | 0.5% | 0.0% | 1.0% | 6.2% | 5.9% | 3.2% | 0.0% |
| A7 | 0.6% | 0.0% | 1.2% | 6.5% | 6.4% | 3.0% | 0.0% |
| A8 | 0.4% | 0.0% | 1.3% | 6.0% | 5.9% | 3.2% | 0.8% |
| A9 | 0.1% | 0.0% | 16.4% | 18.8% | 32.2% | 31.2% | 48.6% |

## 5. Jobs that never appear despite being eligible

- **A1:** Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing.
- **A2:** Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing.
- **A3:** Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing.
- **A4:** Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing.
- **A5:** Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing.
- **A6:** Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing.
- **A7:** Collins (Community Center): PressureWashing, Russo (Maple Market): PressureWashing.
- **A8:** Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing, Russo (Maple Market): PressureWashing.
- **A9:** Collins (Community Center): PressureWashing, Foster (Maplewood Park): PressureWashing, Russo (Maple Market): PressureWashing.

## 6. One sitting: 300 sessions of 50 calls

| Profile | Westbridge calls of 50 (mean; 10th–90th percentile; lowest) | Different Westbridge jobs (mean) | At most 4 different Westbridge jobs | No call from Mrs. Bennett | A customer 3 times in 5 calls in a row | A job 3 times in 5 calls in a row | Mr. Delgado 3 times in 5 calls in a row | A job again with one call between | Mr. Delgado's calls a session (mean) |
|---|---|---|---|---|---|---|---|---|---|
| A1 | 35.1 (31–39; 28) | 16.0 | 0.0% | 0.0% | 11.7% | 1.0% | 0.0% | 22.7% | 2.5 |
| A2 | 35.0 (31–39; 27) | 16.0 | 0.0% | 0.0% | 13.0% | 0.3% | 0.0% | 27.3% | 2.5 |
| A3 | 18.1 (14–22; 9) | 14.3 | 0.0% | 0.0% | 28.3% | 97.7% | 0.0% | 99.3% | 1.2 |
| A4 | 35.2 (31–39; 25) | 15.9 | 0.0% | 0.0% | 10.7% | 1.3% | 0.0% | 20.7% | 2.6 |
| A5 | 17.8 (13–22; 6) | 13.4 | 0.0% | 1.0% | 23.7% | 99.0% | 0.0% | 99.3% | 1.2 |
| A6 | 34.9 (31–39; 26) | 22.6 | 0.0% | 0.0% | 8.3% | 5.3% | 0.0% | 33.3% | 1.9 |
| A7 | 35.1 (31–39; 26) | 22.4 | 0.0% | 0.0% | 8.7% | 3.0% | 0.0% | 37.3% | 2.0 |
| A8 | 35.2 (31–40; 24) | 22.4 | 0.0% | 0.0% | 11.0% | 6.0% | 0.0% | 36.0% | 1.9 |
| A9 | 40.2 (37–44; 30) | 19.1 | 0.0% | 0.0% | 96.7% | 96.7% | 96.7% | 100.0% | 16.9 |

