# Julie's Level 11 and 12 live playtest report (2026-12-20)

Julie's report as she pasted it to Executive Development on 2026-12-20, after version 105 was
published to Grind Line Test. Her words are kept exactly. Her first paste ended partway through section 5; she sent the whole
report straight after, and this is the whole report.

**Executive Development's notes, not part of her report:**
- Section 2's figures (about 50 calls, about 41 Maplewood and 9 Westbridge, and the same four
  assignments: Junction 3, Sawyer 3, Harvest 2, Travel Center 1) are exactly those of her
  version 94 playtest of 2026-12-19
  ([LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md](LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md)). The call
  rules that answered it (the 30/70 split, rotation, customer balance) went live in version 97,
  and checkpoint 1's 8 jobs in version 100. QA's evidence that section 2 comes from the
  earlier build: on today's builds the first Level 11 call is always Mrs. Bennett's Town Hall
  Documents, and none of her nine Westbridge calls is a Town Hall job. The audit (her section 9)
  compares the simulation with her observations either way.
- **Built today** (docs/gameplay/LEVEL_11_12_JOB_INVENTORY.md): 16 Westbridge jobs at Level 11
  (8, plus checkpoint 1's 8) and 9 at Level 12. The about 180 is her directive's target; the rest
  are planned in the inventory, not built.
- Sections 3 to 5 are new.
- **Section 3, Julie's answer (2026-12-20):** asked whether she had Preferred Work or a course set
  during her Level 12 play: "automotive care but i did half way thorugh". QA's simulations
  (docs/gameplay/call-sim/SECTION9_AUDIT_2026-12-20.md, 6fcb6ce) show Mr. Delgado ringing three
  times in about 10 minutes only with an Automotive Care focus, where he takes about a third of all
  calls; with no focus it never happened in 900 sittings. The repeat she reports is the rule
  allowing it, so the repeat fix covers a focused player too.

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

Supports should remain visible below signs where appropriate, but they should not protrude incorrectly across the sign face or outside its intended mounting area.

Preserve existing sign wording, colors, branding and intended placement.

## 6. Pressure-washing jobs — Timing and completion

**Priority: Review and balance**

I am consistently finishing pressure-washing jobs before the timer expires.

Examples include:

- Harvest Foods — Produce Forecourt Wash.
- Westbridge Travel Center — Forecourt Pressure Wash.

The Harvest Foods assignment successfully awarded:

| Reward | Amount |
|---|---:|
| Base pay | $405 |
| Customer tip | $81 (20%) |
| Total payment | $486 |
| Quality | 100% — Perfect |
| XP | 255 |
| Reputation | +1 star |

The screenshot confirms that perfect completion and the associated tip calculation are working for this assignment.

### Required investigation

Review the actual completion times against the configured job duration and intended difficulty.

Do not automatically shorten timers or increase difficulty simply because I am completing these jobs early. First establish whether the timing is appropriate for an experienced player versus a new player.

Preserve the working reward and quality systems.

## 7. Navigation and assignment interface

The Level 12 screenshots show the yellow dotted navigation trail, destination markers and expanded assignment descriptions.

These provide useful information about:

- Customer name.
- Business name.
- Assignment type.
- Remaining distance.
- Job progress.
- Available payment.
- Completion requirements.

Some longer assignment titles and customer names are still truncated in the active assignment panel.

Review text wrapping and available space on mobile so important assignment information remains readable.

Continue checking navigation across sidewalks, roads, commercial properties and building entrances.

## 8. Progression and economy

Level progression successfully reached Level 12 MAX.

The screenshots document the following progression checkpoints:

| Checkpoint | Cash | Reputation |
|---|---:|---:|
| Level 11 | $31,415 | 227 |
| Level 11 | $34,144 | 235 |
| Level 12 MAX | $37,461 | 246 |
| Level 12 MAX | $41,649 | 257 |
| Level 12 MAX | $45,350 | 268 |
| Level 12 MAX | $48,498 | 276 |

Cash and reputation continued increasing after reaching the maximum level.

Job completion screens also continued displaying XP rewards at Level 12 MAX. Verify that this is the intended behavior for the current progression cap.

These observations do not establish that the entire economy or save system is fully validated.

## 9. Required job-system audit

The primary concern is not a lack of content. It is that the player is not experiencing the content we have already built.

Please perform a comprehensive audit of the existing job system before expanding it further.

For each district and player level, establish:

- Total registered job definitions.
- Total eligible job definitions.
- Jobs excluded by level requirements.
- Jobs excluded by equipment requirements.
- Jobs excluded by missing or invalid targets.
- Jobs excluded by other eligibility conditions.
- District selection weights.
- Customer selection weights.
- Recent assignment history.
- Repeat protection and cooldown behavior.
- Physical target selection behavior.
- Callback and declined-call behavior.

Run simulated assignment selections using representative Level 11 and Level 12 player profiles.

Report:

- District distribution.
- Unique assignments offered.
- Assignment frequency.
- Customer frequency.
- Consecutive and near-consecutive repeats.
- Physical target repetition.
- Jobs that never appear despite being intended as eligible.

Compare the simulation results against the actual live playtest observations.

## 10. Acceptance criteria

The fixes should produce the following results:

- Westbridge assignments appear at an appropriate frequency after unlocking the district.
- Players encounter a meaningful variety of existing commercial jobs.
- Identical jobs do not repeatedly appear within short periods when alternatives are available.
- Businesses with multiple eligible vehicles rotate their assignments across those vehicles.
- Cleanup assignments can consistently reach 100%.
- Westbridge signage has properly positioned supports.
- Pressure-washing timing is reviewed without unnecessarily disrupting working mechanics.
- Existing progression, payouts, tips and reputation rewards continue functioning.
- Mobile assignment information remains readable.

## 11. Implementation instructions

Investigate the underlying causes before making broad changes.

Do not:

- Add duplicate jobs to disguise a selection problem.
- Remove Maplewood assignments entirely.
- Arbitrarily change job payouts.
- Increase job difficulty without supporting evidence.
- Rebuild working gameplay systems unnecessarily.
- Fix only the individual examples when the underlying problem affects multiple businesses.

Provide a summary of the root causes, affected systems, files changed, fixes implemented and validation results.

Clearly distinguish verified fixes from items that still require live playtesting.

The objective is to make Westbridge feel like a fully functioning commercial district with diverse customers, assignments and work targets rather than a small repeating collection of jobs.
