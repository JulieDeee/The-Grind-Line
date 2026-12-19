# Maplewood vs Westbridge earnings (Milestone 12.3)

> **Partly superseded (Julie, 2026-12-19 evening):**
> - **Removed completely:** the travel allowance and the new-customer bonus.
> - **Pay:** jobs have fixed payments, balanced on the work, its difficulty and typical travel time,
>   with delivery driving counted in the pay. The quality tips stay.
> - **XP:** XP is set independently of pay, and Level 11 to 12 needs 3,000 XP.
> - **The jobs:** the commercial jobs move to Level 12.
> - **Final numbers** come from playtests.
>
> The current rules are in [MASTER_DEVELOPMENT_ROADMAP.md](MASTER_DEVELOPMENT_ROADMAP.md), section
> 0. This comparison is kept as history and as a starting point for the measured balance.

**State:** **$125 per minute of work provisionally approved 2026-12-15** (Level 11 job pay about
$190–500). The target is about 50% more an hour than average Maplewood play, counting travel,
waiting, work and quality tips. Individual payments are finalized only after the real job times
from Creator Hub Analytics are reviewed. Maplewood's pay and XP are never reduced.

**What this is:**
- **Maplewood:** its Level 10 jobs, from the game's real settings (Config/Jobs, Config/Calls,
  Config/Quality).
- **Westbridge:** the **proposed** Level 11 assignments (MILESTONE_12_3_PLAN.md section 5).
- **How it's built:** both are timed the same way, in game seconds:
  - **waiting for the next call:** 8.5 s (the real 5–12 s gap after a job);
  - **answering:** 4 s;
  - **travel:** see below;
  - **work:** the job's own time;
  - **the reward card:** 5 s.
- **Travel:**
  - Maplewood: about 250 studs between properties.
  - Westbridge: Maplewood → Commerce Park measured in the 12.2 playtest (42 s by bike, 68 s on foot),
    or about 150 studs dock to dock when working job to job.
- **Quality bonus** = the customer tip: 10% at 95%, 20% at 100% (the real tiers). The tip is on the
  work pay, not on the travel allowance.

**It's a model, not real play.** The live game already records real job times (MetricsService →
Creator Hub Analytics: time from accepting to paid, work time and waiting). Before the payments
are finalized, those real Maplewood times should replace the estimates here. I can't open Creator
Hub myself; a screenshot of the job-time dashboard is enough.

Recreate with `lune run tools/westbridge-plan/earnings`.

## Summary

| Like for like (bike, 95% quality) | Per minute, all in | Per hour | vs Maplewood |
|---|---|---|---|
| Maplewood, Level 10 (all job types evenly) | $78 | **$4,659** | — |
| Westbridge at the first proposal ($94 per work minute), job to job | $90 | $5,413 | +16% |
| **Westbridge at $125 per work minute (approved), job to job** | **$121** | **$7,243** | **+55%** |
| **Westbridge at $125, each job starting in Maplewood (with the allowance)** | **$118** | **$7,082** | **+52%** |
| Westbridge at $125, each job from Maplewood, walking | $107 | $6,390 | +37% |
| Maplewood's best five jobs (Home Cleaning, Pressure Washing, Fence Painting, House Cleaning, Center Gardening) | $133–169 | $7,965–10,134 | still above, per minute |

**What it means:**
- **The target is met in the model:** at $125, Westbridge earns about 50–55% more an hour than
  average Maplewood play by bike. On foot the gain is smaller (+37%), because the trips are longer.
- **Maplewood's five best jobs still pay more per minute of work** ($160–200). They're 5 of its 23
  job types, and at Level 11 most calls would be Westbridge's.
- **XP:** stays at about 0.4 XP per $1 (Maplewood's ratio). Level 11 → 12 (1,800 XP) takes about
  35–45 minutes of Westbridge work. The approved thresholds are unchanged.
- **Still to come:** `Config/Economy`'s Level 11 income band ($4,500) is updated to match (about
  $6,000) when the final numbers are set, after the real job times are reviewed. Nothing in the
  game has changed yet.

## Detail (model output, at $125 per work minute)

| Case | Wait | Answer | Travel | Work | Card | **Minutes per job** | Pay | Quality tip | Travel allowance | **Cash per job** | Per work minute | **Per minute, all in** | **Per hour** | XP per hour |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Maplewood, Level 10, bike, 95% | 8 s | 4 s | 10 s | 91 s | 5 s | **2.0** | $138 | $14 | $0 | **$153** | $101 | **$78** | **$4,659** | 1812 |
| Maplewood, Level 10, bike, 100% | 8 s | 4 s | 10 s | 91 s | 5 s | **2.0** | $138 | $28 | $0 | **$166** | $110 | **$85** | **$5,075** | 1812 |
| Maplewood, Level 10, walking, 95% | 8 s | 4 s | 16 s | 91 s | 5 s | **2.1** | $138 | $14 | $0 | **$153** | $101 | **$74** | **$4,434** | 1725 |
| Westbridge L11, each job from Maplewood, bike, 95% | 8 s | 4 s | 38 s | 160 s | 5 s | **3.6** | $335 | $34 | $55 | **$424** | $138 | **$118** | **$7,082** | 2584 |
| Westbridge L11, job to job in Westbridge, bike, 95% | 8 s | 4 s | 6 s | 160 s | 5 s | **3.1** | $335 | $34 | $0 | **$369** | $138 | **$121** | **$7,243** | 3037 |
| Westbridge L11, job to job in Westbridge, bike, 100% | 8 s | 4 s | 6 s | 160 s | 5 s | **3.1** | $335 | $67 | $0 | **$402** | $151 | **$132** | **$7,894** | 3037 |
| Westbridge L11, each job from Maplewood, walking, 95% | 8 s | 4 s | 61 s | 160 s | 5 s | **4.0** | $335 | $34 | $55 | **$424** | $138 | **$107** | **$6,390** | 2332 |

### Maplewood's Level 10 jobs, best paid per minute of work first (real configs)

| Job | Pay | Work time | Per work minute | With travel, wait, answer and card (bike, 95%) |
|---|---|---|---|---|
| FencePainting | $200 | 60 s | $200 | $151 a minute · $9,080 an hour |
| PressureWashing | $250 | 75 s | $200 | $161 a minute · $9,684 an hour |
| HomeCleaning | $300 | 90 s | $200 | $169 a minute · $10,134 an hour |
| HouseCleaning | $175 | 60 s | $175 | $133 a minute · $7,965 an hour |
| CenterGardening | $400 | 150 s | $160 | $149 a minute · $8,938 an hour |
| GroundsGardening | $175 | 75 s | $140 | $113 a minute · $6,797 an hour |
| MixedRoute | $225 | 130 s | $104 | $95 a minute · $5,678 an hour |
| LeafBlowing | $150 | 90 s | $100 | $84 a minute · $5,067 an hour |
| HardwareRoute | $100 | 75 s | $80 | $65 a minute · $3,874 an hour |
| ThreadsRoute | $90 | 70 s | $77 | $61 a minute · $3,666 an hour |
| GroceryRoute | $90 | 70 s | $77 | $61 a minute · $3,666 an hour |
| WindowCleaning | $125 | 100 s | $75 | $65 a minute · $3,905 an hour |
| GroundsMowing | $225 | 210 s | $64 | $63 a minute · $3,763 an hour |
| FloorSweeping | $45 | 45 s | $60 | $42 a minute · $2,492 an hour |
| GroupDogWalk | $125 | 130 s | $58 | $53 a minute · $3,160 an hour |
| DogWalking | $100 | 115 s | $52 | $46 a minute · $2,784 an hour |
| GroundsCleanup | $50 | 60 s | $50 | $38 a minute · $2,270 an hour |
| CarWash | $100 | 120 s | $50 | $45 a minute · $2,690 an hour |
| LawnMowing | $75 | 90 s | $50 | $42 a minute · $2,549 an hour |
| HardwareDelivery | $45 | 60 s | $45 | $34 a minute · $2,064 an hour |
| GroceryDelivery | $45 | 60 s | $45 | $34 a minute · $2,064 an hour |
| ThreadsDelivery | $45 | 60 s | $45 | $34 a minute · $2,064 an hour |
| Gardening | $50 | 90 s | $33 | $28 a minute · $1,689 an hour |

### Westbridge's proposed Level 11 assignments (job to job in Westbridge, bike, 95%)

| Assignment | Pay | Work time | Per work minute | All in, a minute · an hour | From Maplewood (with allowance), a minute · an hour |
|---|---|---|---|---|---|
| Market restock | $315 | 150 s | $126 | $120 · $7,207 | $118 · $7,070 |
| Cold-room sort | $375 | 180 s | $125 | $122 · $7,312 | $120 · $7,176 |
| Dry goods run | $315 | 150 s | $126 | $120 · $7,207 | $118 · $7,070 |
| Kitchen supply | $190 | 90 s | $127 | $111 · $6,639 | $110 · $6,585 |
| Event catering drop | $315 | 150 s | $126 | $120 · $7,207 | $118 · $7,070 |
| Hartwell restock | $315 | 150 s | $126 | $120 · $7,207 | $118 · $7,070 |
| Yard tidy | $375 | 180 s | $125 | $122 · $7,312 | $120 · $7,176 |
| Garment collection | $315 | 150 s | $126 | $120 · $7,207 | $117 · $7,049 |
| Fold and sort | $315 | 150 s | $126 | $120 · $7,207 | $118 · $7,070 |
| Fresh linen delivery | $315 | 150 s | $126 | $120 · $7,207 | $118 · $7,070 |
| Event setup | $500 | 240 s | $125 | $125 · $7,519 | $123 · $7,385 |
| Parcel sort | $375 | 180 s | $125 | $122 · $7,312 | $120 · $7,176 |
| Shop parcels | $315 | 150 s | $126 | $120 · $7,207 | $118 · $7,070 |
| Commons lawn care | $440 | 210 s | $126 | $124 · $7,467 | $118 · $7,059 |
| Town Hall documents | $250 | 120 s | $125 | $115 · $6,907 | $112 · $6,724 |
