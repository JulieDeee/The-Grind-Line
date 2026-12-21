# Automotive Care switched on partway through a Level 12 sitting: rules at 494d71c

Source: 494d71c (HEAD 494d71c). 300 sittings of 50 calls a profile. Julie's Level 11 and 12 live playtest (2026-12-20), section 3, and her answer: she set Automotive Care partway through her Level 12 play.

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
| S1 | calls 1–25 | 90 | 1.0 | 0.8 | 0.0% | 0.0% | 0.0% | 2.2% | 6.9% | 3.9% |
| S1 | calls 26–50 | 89 | 1.0 | 0.8 | 0.0% | 0.0% | 0.0% | 2.6% | 8.4% | 3.8% |
| S2 | calls 1–25 | 90 | 8.6 | 2.0 | 0.0% | 79.7% | 0.0% | 24.2% | 26.4% | 34.3% |
| S2 | calls 26–50 | 90 | 8.3 | 2.0 | 0.0% | 74.7% | 0.0% | 26.1% | 28.4% | 33.4% |
| S3 | calls 1–25 | 90 | 0.9 | 0.8 | 0.0% | 2.3% | 0.0% | 2.1% | 6.9% | 3.8% |
| S3 | calls 26–50 | 90 | 8.4 | 2.0 | 0.0% | 75.3% | 0.3% | 24.1% | 27.2% | 33.7% |
| S1 quick | calls 1–25 | 47 | 1.0 | 0.8 | 0.0% | 0.0% | 10.7% | 2.1% | 6.6% | 4.0% |
| S1 quick | calls 26–50 | 47 | 1.0 | 0.8 | 0.0% | 0.0% | 11.7% | 2.8% | 8.1% | 3.9% |
| S2 quick | calls 1–25 | 47 | 8.4 | 3.0 | 89.7% | 76.7% | 90.0% | 23.2% | 25.5% | 33.5% |
| S2 quick | calls 26–50 | 46 | 8.3 | 3.0 | 88.3% | 71.3% | 89.0% | 26.2% | 28.9% | 33.4% |
| S3 quick | calls 1–25 | 47 | 1.0 | 1.0 | 4.0% | 2.3% | 13.3% | 2.2% | 7.0% | 3.9% |
| S3 quick | calls 26–50 | 46 | 8.4 | 3.0 | 91.3% | 73.0% | 91.3% | 24.7% | 27.3% | 33.7% |

## Automotive Care's jobs after the switch (calls 26–50)

Every Automotive Care assignment that can ring on the settled Level 12 save, and its calls per sitting in the second half. The share is of Automotive Care's calls there.

| Customer | Job | S2 | S3 | S2 quick | S3 quick |
|---|---|---|---|---|---|
| Delgado (Precision Auto Spa) | ExteriorDetail | 8.35 (100.0%) | 8.44 (100.0%) | 8.34 (100.0%) | 8.44 (100.0%) |

Automotive Care calls from below the six-level window (not in the list above), per sitting in the second half:

- **S2:** 0.00.
- **S3:** 0.00.
- **S2 quick:** 0.00.
- **S3 quick:** 0.00.

