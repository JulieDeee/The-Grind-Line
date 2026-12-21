# Automotive Care switched on partway through a Level 12 sitting: Gameplay's branch 1a3827f, with Westbridge Auto Service's cars not ready (Mr. Ellis never rings)

Source: Gameplay's branch gameplay/playtest-fixes at 1a3827f (main be389a1 merged in). QA's harness stand-in `JobService.carsReady` returns false for Westbridge Auto Service only, as in the game until World moves its cars (Gameplay's Studio check, 2026-12-21). 300 sittings of 50 calls a profile. Julie's Level 11 and 12 live playtest (2026-12-20), section 3, and her answer: she set Automotive Care partway through her Level 12 play.

**How:** QA's call simulator runs the game's own CallService, Calls, MessageService and configs on a simulated clock, one player, a settled Level 12 save (everyone met), every call accepted. Preferred Work is switched with CallService's own "Prefer" action, once call 25 is answered and its job is over. Each job takes the ride (25 s in the district, 80 s across) plus its call's time, a little more or less; "quick" profiles take 35% of the call's time, about what Gameplay measured for Westbridge's jobs (gameplay-job-times-2026-12-20), since most end at their minimum. Each half of the sitting is counted apart: calls 1–25 and 26–50.

## The profiles

- **S1:** Level 12, settled, no Preferred Work, at the calls' own times.
- **S2:** Level 12, settled, Preferred Work Automotive Care from the start, at the calls' own times.
- **S3:** Level 12, settled, Automotive Care switched on after call 25 (Julie's way), at the calls' own times.
- **S1 quick:** Level 12, settled, no Preferred Work, at 35% of the calls' times.
- **S2 quick:** Level 12, settled, Preferred Work Automotive Care from the start, at 35% of the calls' times.
- **S3 quick:** Level 12, settled, Automotive Care switched on after call 25 (Julie's way), at 35% of the calls' times.

## Each half of the sitting

| Profile | Half | Minutes (mean) | Mr. Delgado's calls (mean) | His most in any 10 minutes (mean) | Sittings with 3 or more of his in 10 minutes | Sittings with 3 of his in 5 calls in a row | Sittings with any one customer 3 or more times in 10 minutes | Same job in the 3 calls before | Same customer in the 3 calls before | Automotive Care's share of calls |
|---|---|---|---|---|---|---|---|---|---|---|
| S1 | calls 1–25 | 86 | 1.7 | 1.0 | 0.0% | 0.0% | 0.0% | 2.6% | 6.1% | 11.0% |
| S1 | calls 26–50 | 86 | 1.7 | 1.0 | 0.0% | 0.0% | 0.0% | 2.7% | 8.1% | 10.8% |
| S2 | calls 1–25 | 70 | 4.7 | 1.9 | 0.0% | 2.7% | 0.0% | 0.7% | 8.1% | 50.3% |
| S2 | calls 26–50 | 70 | 4.8 | 1.9 | 0.0% | 5.7% | 0.0% | 0.9% | 9.0% | 49.9% |
| S3 | calls 1–25 | 86 | 1.7 | 1.0 | 0.0% | 0.0% | 0.0% | 2.4% | 6.0% | 11.1% |
| S3 | calls 26–50 | 70 | 4.6 | 1.8 | 0.0% | 3.0% | 0.0% | 0.8% | 8.5% | 49.7% |
| S1 quick | calls 1–25 | 46 | 1.7 | 1.1 | 0.0% | 0.0% | 0.0% | 2.4% | 5.6% | 10.8% |
| S1 quick | calls 26–50 | 46 | 1.7 | 1.1 | 0.0% | 0.0% | 0.0% | 2.5% | 7.0% | 10.7% |
| S2 quick | calls 1–25 | 39 | 4.6 | 2.0 | 0.0% | 0.0% | 0.0% | 0.7% | 7.1% | 47.6% |
| S2 quick | calls 26–50 | 39 | 4.8 | 2.0 | 0.0% | 0.0% | 0.0% | 0.7% | 8.0% | 48.2% |
| S3 quick | calls 1–25 | 46 | 1.6 | 1.2 | 0.0% | 0.0% | 0.0% | 2.0% | 5.7% | 10.6% |
| S3 quick | calls 26–50 | 38 | 4.7 | 2.0 | 0.0% | 0.0% | 0.0% | 0.7% | 7.4% | 48.8% |

## Automotive Care's jobs after the switch (calls 26–50)

Every Automotive Care assignment that can ring on the settled Level 12 save, and its calls per sitting in the second half. The share is of Automotive Care's calls there.

| Customer | Job | S2 | S3 | S2 quick | S3 quick |
|---|---|---|---|---|---|
| Delgado (Precision Auto Spa) | ContractDetail | 2.37 (19.0%) | 2.27 (18.3%) | 2.37 (19.7%) | 2.35 (19.3%) |
| Delgado (Precision Auto Spa) | ExteriorDetail | 2.39 (19.2%) | 2.37 (19.1%) | 2.41 (20.0%) | 2.36 (19.3%) |
| Ellis (Westbridge Auto Service) | ServiceDetail | 0.00 (0.0%) | 0.00 (0.0%) | 0.00 (0.0%) | 0.00 (0.0%) |
| Jensen (Motor Row Collision & Recovery) | CollectionDetail | 1.85 (14.9%) | 1.99 (16.0%) | 1.81 (15.0%) | 1.89 (15.5%) |
| Quinn (Premier Automotive) | ShowroomDetail | 1.94 (15.5%) | 1.91 (15.4%) | 1.83 (15.1%) | 1.81 (14.9%) |
| Turner (Westbridge Commercial Motors) | FleetDetail | 1.99 (15.9%) | 1.94 (15.7%) | 1.81 (15.0%) | 1.88 (15.4%) |
| Young (Economy Motors) | LotDetail | 1.93 (15.5%) | 1.94 (15.6%) | 1.83 (15.1%) | 1.91 (15.7%) |

Automotive Care calls from below the six-level window (not in the list above), per sitting in the second half:

- **S2:** 0.00.
- **S3:** 0.00.
- **S2 quick:** 0.00.
- **S3 quick:** 0.00.

