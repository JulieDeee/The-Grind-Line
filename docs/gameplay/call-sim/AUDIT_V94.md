# Call selection audit at Levels 11 and 12: rules at 62c722a

Source: 62c722a (HEAD 62c722a). Version 6 window on: true. Each profile: one run of 4000 calls, and 300 sessions of 50 calls. Julie's Level 11 and 12 live playtest (2026-12-20), section 9.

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
| A1 | 44.1% | 55.9% | 0.0% | 19 of 19 | 40 of 40 | 8 | 17 |
| A2 | 43.8% | 56.2% | 0.0% | 19 of 19 | 40 of 40 | 8 | 29 |
| A3 | 22.1% | 77.9% | 50.3% | 19 of 19 | 40 of 40 | 8 (0) | 18 |
| A4 | 45.2% | 54.8% | 0.0% | 19 of 19 | 40 of 40 | 8 | 17 |
| A5 | 22.2% | 77.8% | 49.5% | 19 of 19 | 40 of 40 | 8 (0) | 18 |
| A6 | 69.6% | 30.4% | 0.0% | 23 of 23 | 41 of 41 | 17 | 15 |
| A7 | 68.8% | 31.2% | 0.0% | 23 of 23 | 41 of 41 | 17 | 15 |
| A8 | 69.3% | 30.7% | 0.0% | 23 of 23 | 41 of 41 | 17 | 21 |
| A9 | 83.9% | 16.1% | 0.0% | 23 of 23 | 41 of 41 | 17 (1) | 16 |

## 3. Assignment and customer frequency

| Profile | Most-offered Westbridge job (share of Westbridge calls) | Least-offered Westbridge job | Busiest customer (share of all calls) | Second | Mr. Delgado (share of all calls) |
|---|---|---|---|---|---|
| A1 | ForecourtWash 13.4% | TownHallLawn 11.6% | Collins (Community Center) 17.6% | Bennett (Westbridge Town Hall) 10.6% | 5.4% |
| A2 | ExteriorDetail 14.1% | TownHallLawn 11.1% | Collins (Community Center) 18.0% | Bennett (Westbridge Town Hall) 10.0% | 6.2% |
| A3 | StorefrontWindows 14.1% | TownHallDocuments 11.1% | Davis (Maplewood Apts 2A) 27.2% | Alvarez (12 Oak Ln) 10.9% | 2.6% |
| A4 | ExteriorDetail 13.4% | TownHallLawn 11.6% | Collins (Community Center) 17.5% | Bennett (Westbridge Town Hall) 10.7% | 6.0% |
| A5 | ForecourtWash 13.7% | TownHallLawn 11.6% | Davis (Maplewood Apts 2A) 26.8% | Collins (Community Center) 9.9% | 2.6% |
| A6 | StorefrontWindows 8.2% | DryGoodsRun 3.7% | Becker (Harvest Foods) 10.9% | Sawyer (Sawyer Lumber) 8.7% | 5.4% |
| A7 | ExteriorDetail 8.6% | ShopParcels 3.9% | Becker (Harvest Foods) 10.7% | Sawyer (Sawyer Lumber) 8.3% | 5.9% |
| A8 | YardCleanup 9.1% | TownHallDocuments 3.5% | Becker (Harvest Foods) 11.1% | Sawyer (Sawyer Lumber) 9.1% | 5.3% |
| A9 | ExteriorDetail 60.3% | MarketRestock 1.6% | Delgado (Precision Auto Spa) 50.6% | Becker (Harvest Foods) 5.8% | 50.6% |

## 4. Repeats and targets

| Profile | Same job as the call before | Same customer as the call before | Same job with one call between | Same customer with one call between | Job seen in the 5 calls before | Same target (work site) in the 5 calls before | Mr. Delgado with one call between (share of his calls) |
|---|---|---|---|---|---|---|---|
| A1 | 0.8% | 0.0% | 3.0% | 7.3% | 20.3% | 14.7% | 2.8% |
| A2 | 0.6% | 0.0% | 2.8% | 7.5% | 19.1% | 13.7% | 6.1% |
| A3 | 5.1% | 0.0% | 14.2% | 14.4% | 44.6% | 28.4% | 2.9% |
| A4 | 0.8% | 0.0% | 3.3% | 7.8% | 19.1% | 13.9% | 4.1% |
| A5 | 5.0% | 0.0% | 13.7% | 13.9% | 43.9% | 26.8% | 1.9% |
| A6 | 0.4% | 0.0% | 2.6% | 5.1% | 17.2% | 13.8% | 1.9% |
| A7 | 0.3% | 0.0% | 2.4% | 4.7% | 16.7% | 13.6% | 2.5% |
| A8 | 0.4% | 0.0% | 2.8% | 5.3% | 17.9% | 14.7% | 3.7% |
| A9 | 25.6% | 25.6% | 26.4% | 26.9% | 53.5% | 52.6% | 51.2% |

## 5. Jobs that never appear despite being eligible

- **A1:** none.
- **A2:** none.
- **A3:** none.
- **A4:** none.
- **A5:** none.
- **A6:** none.
- **A7:** none.
- **A8:** none.
- **A9:** none.

## 6. One sitting: 300 sessions of 50 calls

| Profile | Westbridge calls of 50 (mean; 10th–90th percentile; lowest) | Different Westbridge jobs (mean) | At most 4 different Westbridge jobs | No call from Mrs. Bennett | A customer 3 times in 5 calls in a row | A job 3 times in 5 calls in a row | Mr. Delgado 3 times in 5 calls in a row | A job again with one call between | Mr. Delgado's calls a session (mean) |
|---|---|---|---|---|---|---|---|---|---|
| A1 | 20.1 (16–24; 11) | 7.5 | 0.0% | 0.0% | 34.0% | 10.7% | 0.0% | 80.7% | 2.5 |
| A2 | 17.2 (13–22; 8) | 7.3 | 0.0% | 0.3% | 50.7% | 15.0% | 0.0% | 82.3% | 1.9 |
| A3 | 10.1 (7–13; 4) | 5.9 | 13.3% | 8.0% | 76.3% | 94.0% | 0.0% | 99.7% | 1.3 |
| A4 | 22.0 (18–27; 13) | 7.6 | 0.0% | 0.0% | 30.0% | 11.3% | 0.7% | 76.0% | 2.8 |
| A5 | 11.1 (8–14; 5) | 6.2 | 8.3% | 4.0% | 71.3% | 91.0% | 0.0% | 100.0% | 1.3 |
| A6 | 34.7 (31–38; 26) | 14.8 | 0.0% | 1.0% | 14.0% | 4.7% | 0.0% | 72.0% | 2.7 |
| A7 | 34.7 (31–38; 26) | 14.6 | 0.0% | 1.3% | 11.0% | 5.7% | 0.3% | 73.3% | 2.7 |
| A8 | 34.6 (31–38; 25) | 14.6 | 0.0% | 0.7% | 14.0% | 3.7% | 0.0% | 70.3% | 2.7 |
| A9 | 41.8 (38–45; 35) | 11.3 | 0.0% | 8.0% | 100.0% | 100.0% | 100.0% | 100.0% | 25.1 |

