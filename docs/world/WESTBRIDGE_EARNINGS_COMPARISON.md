# Maplewood vs Westbridge earnings (Milestone 12.3, for your decision)

**State:** Prepared 2026-12-15, before the individual Westbridge job payments are finalized. Nothing
in the game changes: Maplewood's pay and XP stay as they are.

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
| Westbridge, Level 11, job to job | $90 | **$5,413** | **+16%** |
| Westbridge, Level 11, each job starting in Maplewood (with the travel allowance) | $92 | **$5,525** | **+19%** |
| Maplewood's best five jobs (Home Cleaning, Pressure Washing, Fence Painting, House Cleaning, Center Gardening) | $133–169 | $7,965–10,134 | Westbridge earns **about half** |

**Finding: the proposed Westbridge pay is not yet meaningful progression.**
- **Close to the average:** on the same footing, Westbridge's Level 11 work earns only about 16–19%
  more per hour than an average Maplewood hour.
- **Below the best jobs:** Westbridge pays **$94 per minute of work**, while Maplewood's five best
  jobs pay **$160–200 per minute of work**. A player who gets those calls earns more in Maplewood.
- **Why the plan's figure looked better:** the "30–45% more" in the plan came from the economy
  model's slower Level 10 player (60 s between jobs, $3,396 an hour). On that same slower footing,
  Westbridge comes to about $4,500 (+33%). Both comparisons are fair; neither makes Westbridge feel
  like a clear step up.

## Recommendation (for your decision)

**Raise the Westbridge rate from $94 to $125 per minute of work** (cargo factors unchanged).

**What it does:**
- **Westbridge's hour:** about **$7,100** like for like, **about 50% more** than an average
  Maplewood hour.
- **Maplewood's best jobs:** still pay more per minute, but they're 5 of 23 job types. At Level 11,
  most calls would be Westbridge's.
- **Per-job pay** becomes about **$190–500** (Kitchen supply $190 … Event setup $500). That's above
  the provisionally approved $190–440 range, so it needs your OK.
- **XP:** keeps Maplewood's ratio (about 0.4 XP per $1), so Level 11 → 12 (1,800 XP) takes about
  40 minutes of Westbridge work (about 45 at $94). Raising the 1,800 threshold is an option if
  you want Level 11 to last longer.
- **Unchanged:** the travel allowance ($6 per 100 studs) and Maplewood's pay and XP.
- **A matching update:** `Config/Economy`'s Level 11 income band ($4,500) would rise to about
  $6,000, so later levels (12–20) keep stepping up from there. Proposed with the final numbers,
  after the real Maplewood times are in.

**The alternative:** keep $94 per minute (about +16–19%), and rely on bigger cargo, vehicles and
business ownership for the step up later.

## Detail (model output)


| Case | Wait | Answer | Travel | Work | Card | **Minutes per job** | Pay | Quality tip | Travel allowance | **Cash per job** | Per work minute | **Per minute, all in** | **Per hour** | XP per hour |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Maplewood, Level 10, bike, 95% | 8 s | 4 s | 10 s | 91 s | 5 s | **2.0** | $138 | $14 | $0 | **$153** | $101 | **$78** | **$4,659** | 1812 |
| Maplewood, Level 10, bike, 100% | 8 s | 4 s | 10 s | 91 s | 5 s | **2.0** | $138 | $28 | $0 | **$166** | $110 | **$85** | **$5,075** | 1812 |
| Maplewood, Level 10, walking, 95% | 8 s | 4 s | 16 s | 91 s | 5 s | **2.1** | $138 | $14 | $0 | **$153** | $101 | **$74** | **$4,434** | 1725 |
| Westbridge L11, each job from Maplewood, bike, 95% | 8 s | 4 s | 38 s | 160 s | 5 s | **3.6** | $250 | $25 | $55 | **$331** | $103 | **$92** | **$5,525** | 2044 |
| Westbridge L11, job to job in Westbridge, bike, 95% | 8 s | 4 s | 6 s | 160 s | 5 s | **3.1** | $250 | $25 | $0 | **$276** | $103 | **$90** | **$5,413** | 2402 |
| Westbridge L11, job to job in Westbridge, bike, 100% | 8 s | 4 s | 6 s | 160 s | 5 s | **3.1** | $250 | $50 | $0 | **$300** | $113 | **$98** | **$5,899** | 2402 |
| Westbridge L11, each job from Maplewood, walking, 95% | 8 s | 4 s | 61 s | 160 s | 5 s | **4.0** | $250 | $25 | $55 | **$331** | $103 | **$83** | **$4,985** | 1844 |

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
| Market restock | $235 | 150 s | $94 | $90 · $5,379 | $93 · $5,560 |
| Cold-room sort | $280 | 180 s | $93 | $91 · $5,453 | $93 · $5,600 |
| Dry goods run | $235 | 150 s | $94 | $90 · $5,379 | $93 · $5,560 |
| Kitchen supply | $140 | 90 s | $93 | $82 · $4,892 | $88 · $5,263 |
| Event catering drop | $235 | 150 s | $94 | $90 · $5,379 | $93 · $5,560 |
| Hartwell restock | $235 | 150 s | $94 | $90 · $5,379 | $93 · $5,560 |
| Yard tidy | $280 | 180 s | $93 | $91 · $5,453 | $93 · $5,600 |
| Garment collection | $235 | 150 s | $94 | $90 · $5,379 | $88 · $5,261 |
| Fold and sort | $235 | 150 s | $94 | $90 · $5,379 | $93 · $5,560 |
| Fresh linen delivery | $235 | 150 s | $94 | $90 · $5,379 | $93 · $5,560 |
| Event setup | $375 | 240 s | $94 | $94 · $5,646 | $96 · $5,740 |
| Parcel sort | $280 | 180 s | $93 | $91 · $5,453 | $93 · $5,600 |
| Shop parcels | $235 | 150 s | $94 | $90 · $5,379 | $93 · $5,560 |
| Commons lawn care | $330 | 210 s | $94 | $93 · $5,600 | $91 · $5,444 |
| Town Hall documents | $190 | 120 s | $95 | $87 · $5,249 | $85 · $5,110 |
