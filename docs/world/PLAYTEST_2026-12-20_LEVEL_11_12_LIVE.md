# Julie's Level 11 and 12 live playtest report (2026-12-20)

Julie's report as she pasted it to Executive Development on 2026-12-20, after version 105 was
published to Grind Line Test. Her words are kept exactly. **The paste ended partway through
section 5** (marked below); Executive Development has asked for the rest.

**Executive Development's notes, not part of her report:**
- Section 2's figures (about 50 calls, about 41 Maplewood and 9 Westbridge, and the same four
  assignments: Junction 3, Sawyer 3, Harvest 2, Travel Center 1) are exactly those of her
  version 94 playtest of 2026-12-19
  ([LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md](LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md)). The call
  rules that answered it (the 30/70 split, rotation, customer balance) went live in version 97,
  and checkpoint 1's 8 jobs in version 100. Executive Development has asked her whether section 2
  describes today's builds.
- Sections 3 to 5 are new.

---

# THE GRIND LINE — LEVEL 11 & 12 LIVE PLAYTEST REPORT

## 1. Playtesting overview

I officially reached Level 11 and subsequently progressed to Level 12 MAX through gameplay.

Testing included job distribution, assignment variety, commercial properties, equipment, navigation, job completion, rewards and environmental details.

Although progression is working, several issues need attention, particularly the lack of job variety and repeated assignment targets.

## 2. Level 11 — Job distribution and repetition

**Priority: High**

During Level 11 testing, I received approximately 50 calls.

- Maplewood: approximately 41 calls (82%).
- Westbridge: approximately 9 calls (18%).

The nine Westbridge assignments consisted of:

| Business | Assignment | Occurrences |
|---|---|---:|
| Junction Freight & Parcel | Floor sweeping | 3 |
| Sawyer Lumber & Building Supply | Yard cleanup | 3 |
| Harvest Foods | Window cleaning | 2 |
| Westbridge Travel Center | Pressure washing | 1 |

Only four distinct assignments appeared across nine Westbridge jobs.

I believe we have approximately 180 different Level 11 jobs in Westbridge. If that number is correct, the player is experiencing only a tiny fraction of the available content.

### Required investigation

- Verify the actual number of registered and eligible Westbridge jobs at Level 11.
- Determine whether all intended jobs are connected to the live call system.
- Audit district weighting, level requirements, equipment requirements and other eligibility filters.
- Determine why Maplewood continues to dominate incoming calls after Westbridge unlocks.
- Check whether certain customers or job definitions are disproportionately weighted.
- Review whether declined calls and callbacks are affecting the selection pool.
- Verify that completed assignments have appropriate repeat protection.

Maplewood should remain playable, but it should not overwhelm the newly unlocked district.

Do not create additional jobs to solve this problem until we understand why the existing content is not appearing.

## 3. Level 12 — Continued job repetition

**Priority: High**

At Level 12 MAX, I began receiving a wider variety of Westbridge assignments, including:

| Assignment | Customer | Base pay |
|---|---|---:|
| Hartwell Restock | Mr. Sawyer | $315 |
| Produce Forecourt Wash | Mr. Ortiz | $405 |
| Forecourt Leaf Clearing | Mr. Hayes | $155 |
| Lobby and Hall Sweep | Mrs. Bennett | $155 |
| Forecourt Pressure Wash | Mr. Dawson | $375 |
| Town Hall Lawn | Mrs. Bennett | $440 |
| Event Setup | Ms. Parker | $500 |
| Yard Cleanup | Mr. Sawyer | $250 |
| Exterior Detail | Mr. Delgado | $315 |
| Main Street Route | Mr. Russo | $225 |

However, repetition remains a problem.

### Precision Auto Spa — Mr. Delgado

I received and performed the Exterior Detail assignment three times within approximately 10 minutes.

Two of those assignments occurred with only one other job between them.

Additionally, Precision Auto Spa has multiple vehicles in the garage and on the exterior lot, but all three assignments required detailing the exact same vehicle.

There are two separate issues:

1. The same assignment is being offered too frequently.
2. The same physical vehicle is being selected repeatedly.

### Required fix

Audit assignment selection and physical target selection separately.

- Implement or correct recent-job repeat protection.
- Rotate through eligible vehicles at Precision Auto Spa.
- Include appropriate vehicles in both the garage and exterior lot.
- Verify that each eligible vehicle has the necessary job configuration.
- Avoid selecting the same vehicle repeatedly when other eligible vehicles are available.

Apply this investigation to other businesses with multiple potential job targets, not just Precision Auto Spa.

## 4. Sawyer Lumber — Inaccessible litter

**Priority: High**

Business: Sawyer Lumber & Building Supply  
Customer: Mr. Sawyer  
Assignment: Yard Cleanup  
Base pay: $250

During yard cleanup, litter appeared underneath or immediately beside a parked Sawyer Lumber vehicle.

The screenshot shows the assignment at 88% completion with litter remaining near the vehicle.

Players should not lose the opportunity to earn a perfect-completion bonus because litter spawned underneath an environmental object.

### Required fix

- Inspect all litter spawn positions at Sawyer Lumber.
- Check for intersections with parked vehicles, lumber stacks, shelving, equipment and other obstacles.
- Ensure every litter item can be reached and collected.
- Audit other commercial cleanup locations for the same problem.
- Verify that 100% completion is consistently achievable.

## 5. Westbridge signage — Exposed support stakes

**Priority: Medium — District-wide visual correction**

Several signs have visible support stakes positioned on the outside or front of the sign face rather than properly concealed behind it.

Examples shown in the screenshots include:

- Star Laundry directional signage.
- Green Vans/Couriers ground-level door signage.

### Required fix

Inspect **every sign throughout Westbridge**, not just the two examples identified.

Check:

- Directional signs.
- Business signs.
- Delivery and courier signs.
- Loading dock signs.
- Parking signs.
- Commercial property signs.
- Freestanding informational signs.
- Roadside signage.

Correct the placement of the mounting stakes and supports so they sit properly behind or underneath the sign panels.

Supports should remain visible below signs where

*(The paste ended here.)*
