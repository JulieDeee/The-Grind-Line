# Julie's directive: the Level 11–12 gameplay expansion (2026-12-20)

*Recorded by Executive Development, verbatim, as Julie gave it. It answers
[APPROVAL_REQUEST_2026-12-20.md](APPROVAL_REQUEST_2026-12-20.md). How it's assigned is in the
roadmap and in each department's brief. Where anything earlier disagrees, this wins.*

---

# Executive Development Directive — Level 11–12 Gameplay Expansion
**December 20, 2026**

Following my review of the Level 11–12 job inventory, the following decisions and additional development requirements are approved.

## 1. Approval decisions

**Decision 1 — Approved**

Bring Ms. Moretti, Mrs. Chen, Ms. Vasquez and Ms. Parker into Level 11 for their businesses' maintenance assignments. Their more advanced delivery and logistics assignments remain at Level 12.

Proceed with the necessary revisions to their introductions.

**Decision 2 — Defer**

The Enterprise Center's six grounds assignments will remain on the backlog until the building officially opens. We have sufficient Level 11 content without introducing this property prematurely.

**Decision 3 — Approved**

Shorten Sawyer's contractor counter by five studs to improve access between the store and warehouse. Maintain the appearance and functionality of the store. also increase the lighting inside of sawyers as it is very dark in there.

**Decision 4 — Approved with safeguards**

If a vehicle continuously obstructs an assignment for two minutes, the player may return the assignment without losing a reputation star.

- Pay the player proportionally for verified work completed.
- Do not pay for time spent waiting.
- Do not award a completion tip or completion star.
- Prevent duplicate payments for previously completed work.
- Review partial XP separately to prevent exploitation.

**Decision 5 — Approved**

Hold the five Motor Row apron and driveway washing assignments until the vehicle safety system is implemented and tested.

Transportation and Gameplay should actively work toward releasing all 40 vehicle-dependent assignments.

**Decision 6 — Approved and expanded**

Approve the four proposed Level 12 assignments: the produce, parcel and linen rounds and event teardown.

However, Level 12 requires a considerably larger expansion, as detailed below.

**Decision 7 — Approved**

Correct Mrs. Bennett's introduction.

Minor grammatical corrections that do not change gameplay, customer personality or story direction no longer require my individual approval.

**Decision 8 — Approved**

Add the Town Hall and Precision Auto Spa window cleaning assignments.

Ensure they meet our minimum 70-second and maximum five-minute workload requirements. If Town Hall's three panes do not provide sufficient work, consider combining them with another appropriate maintenance task.

**Decision 9 — Approved**

Proceed with the Icon Pack save structure, including active selection, permanent ownership and Robux receipt handling.

Use the shared purchase receipt handler and protect existing player saves. Verify persistence, duplicate receipt protection, compatibility with older saves and player-data attribute limits.

Coordinate with UI/UX & Phone Development. All 13 new Icon Packs are available when Shopping unlocks at Level 1, using the latest approved individual pack pricing.

## 2. Revised XP progression

I am increasing the XP requirements beginning at Level 7. The early levels should remain easy, but progression should become more substantial as players prepare to enter Westbridge.

The following table supersedes previous XP progression requirements.

| Progression | Required XP | Cumulative XP |
|---|---:|---:|
| Level 1 → 2 | 25 | 25 |
| Level 2 → 3 | 60 | 85 |
| Level 3 → 4 | 90 | 175 |
| Level 4 → 5 | 120 | 295 |
| Level 5 → 6 | 150 | 445 |
| Level 6 → 7 | 180 | 625 |
| Level 7 → 8 | 250 | 875 |
| Level 8 → 9 | 500 | 1,375 |
| Level 9 → 10 | 750 | 2,125 |
| Level 10 → 11 | 1,500 | 3,625 |
| Level 11 → 12 | 3,000 | 6,625 |

### Job XP balancing

As assignments become harder, longer and more specialized, their XP rewards should increase accordingly.

Gameplay must consider:

- Actual assignment duration.
- Required travel.
- Number and complexity of objectives.
- Equipment requirements.
- Required skills and qualifications.
- Commercial versus residential responsibilities.

Players should not find that repeating easier Maplewood assignments is consistently more efficient for earning XP than completing newly unlocked Westbridge assignments.

Better equipment should improve earning efficiency without reducing an assignment's established XP reward.

Provide a consistent pay and XP balancing framework based on measured gameplay. I do not want development repeatedly interrupted for approval of every small group of routine assignments. Bring significant balancing decisions and exceptions to me.

### Existing player protection

Before implementing the revised thresholds:

- Verify the current progression configuration.
- Preserve existing player levels, earned XP, cash, reputation, skills, equipment and purchases.
- Do not demote players who have already reached a level.
- Establish how existing progress toward the next level will be retained.
- Test the changes against isolated copies of existing player saves.
- Confirm that migration cannot duplicate or remove earned progression.

## 3. Level 11 bicycle delivery expansion

The current Level 11 inventory is heavily concentrated on commercial maintenance.

Players have already invested in bicycles, baskets, racks and panniers during Maplewood. These investments must continue to provide meaningful earning opportunities throughout Westbridge.

Other than the existing Community Center to Town Hall document run, I do not see a sufficient bicycle delivery inventory.

Please evaluate and develop the following 15 additional Level 11 bicycle delivery assignments.

| Pickup | Destination | Assignment |
|---|---|---|
| Westbridge Produce | Maple Market | Fresh produce order |
| Harvest Foods | Copper Spoon | Kitchen ingredients |
| Copper Spoon | Westbridge Auto Service | Staff lunch order |
| Copper Spoon | Town Hall | Staff lunch order |
| Star Laundry | Premier Automotive | Clean staff uniforms |
| Star Laundry | Copper Spoon | Clean aprons |
| Brightwater Linen | Travel Center | Small towel order |
| Sawyer Lumber | Westbridge Auto Service | Small hardware order |
| Sawyer Lumber | T&L Academy | Maintenance supplies |
| Junction Freight | Economy Motors | Small parcel delivery |
| Junction Freight | Premier Automotive | Small parcel delivery |
| Junction Freight | Town Hall | Office parcel delivery |
| Junction Freight | Lakeside Events | Small event supplies |
| Town Hall | T&L Academy | Administrative documents |
| Town Hall | Community Center | Community notices |

These assignments should use existing delivery mechanics wherever possible.

Verify that each order is realistically sized for a bicycle and its available cargo equipment. Do not require players to carry commercial-sized loads on bicycles.

Use appropriate existing customers, pickup points and safe delivery locations.

## 4. Level 12 bicycle courier expansion

Level 12 should introduce more advanced commercial courier responsibilities, including multiple stops, collections and return deliveries.

Evaluate the following 15 assignments.

| Assignment | Proposed route |
|---|---|
| Commercial produce round | Westbridge Produce → Maple Market → Copper Spoon |
| Kitchen supply round | Harvest Foods → Copper Spoon → Travel Center |
| Staff lunch round | Copper Spoon → three local businesses |
| Uniform delivery round | Star Laundry → three Motor Row businesses |
| Laundry collection round | Three businesses → Star Laundry |
| Commercial linen round | Brightwater Linen → Travel Center → Lakeside Events |
| Contractor supply round | Sawyer Lumber → Auto Service → T&L Academy |
| Motor Row parcel round | Junction Freight → three dealerships |
| Commerce Park parcel round | Junction Freight → three commercial businesses |
| Municipal document round | Town Hall → Community Center → T&L Academy |
| Event supply delivery | Junction Freight → Lakeside Events |
| Event supply return | Lakeside Events → Junction Freight |
| Residential parcel round | Junction Freight → Linden Court residences |
| Residential grocery round | Maple Market → Westbridge residences |
| Residential laundry round | Star Laundry → Westbridge residences |

Review these against the existing Level 12 inventory and the four newly approved assignments to eliminate duplicates.

Bicycle-based players must be able to continue progressing through Levels 11 and 12 without being forced to purchase a car.

Future vehicles should unlock larger and more profitable assignments rather than make previous transportation investments obsolete.

## 5. Level 12 commercial operations expansion

Level 12 currently has only nine unique assignments, increasing to 13 with the four proposed additions. This is insufficient compared with Level 11.

We have already invested considerable development time in commercial buildings, warehouses, kitchens, laundry facilities, showrooms and workstations. We need to utilize those environments.

Evaluate the following additional 32 commercial assignments.

| Business | Proposed assignments | Quantity |
|---|---|---:|
| Westbridge Produce | Produce sorting, packing orders, shelf restocking | 3 |
| Harvest Foods | Inventory checks, packing dry goods, sorting shipments | 3 |
| Copper Spoon | Ingredient preparation, catering order packing, kitchen restocking | 3 |
| Sawyer Lumber | Hardware order picking, materials sorting, contractor order preparation | 3 |
| Star Laundry | Laundry sorting, folding, garment packing | 3 |
| Brightwater Linen | Linen sorting, towel folding, commercial order preparation | 3 |
| Junction Freight | Parcel sorting, shipment scanning, order staging | 3 |
| Lakeside Events | Event setup, equipment collection, event teardown | 3 |
| Travel Center | Convenience store restocking, supply deliveries | 2 |
| Economy Motors | Vehicle preparation, accessory inventory | 2 |
| Premier Automotive | Showroom preparation, customer handover preparation | 2 |
| T&L Academy | Training material organization, equipment inventory | 2 |
| **Total** | | **32** |

Gameplay should conduct a property-by-property review with World Development and identify:

- Assignments that can reuse existing mechanics.
- Assignments requiring minor adaptations.
- Assignments requiring entirely new mechanics.
- Existing workstations and equipment that can be utilized.
- Missing workstations or equipment.
- Vehicle safety requirements.
- Appropriate workload, pay and XP.
- Duplicate assignments already in the inventory.

Level 11 introduces players to maintaining commercial businesses. Level 12 should begin introducing them to the actual operations of those businesses.

Do not introduce advanced equipment or licensed vehicle responsibilities prematurely.

## 6. Revised development inventory

Our expanded planning inventory is now:

| Category | Level 11 | Level 12 |
|---|---:|---:|
| Currently playable | 8 | 9 |
| Existing mechanics expansion | 101 | — |
| Studio checks required | 13 | — |
| Vehicle safety dependent | 40 | — |
| Four proposed Level 12 additions | — | 4 |
| Additional commercial operations | — | 32 |
| Additional bicycle deliveries and courier work | 15 | 15 |
| **Potential total** | **177** | **60** |

**Combined potential inventory: 237 assignments**, excluding the Enterprise Center's six deferred assignments.

These are development planning totals, not verified unique assignment counts.

Gameplay must consolidate everything into one master Level 11–12 job inventory, remove duplicates and identify any replacement assignments needed to maintain sufficient variety.

The objective is approximately 177 Level 11 assignments and 60 Level 12 assignments, subject to practical gameplay and property constraints.

## 7. Phone call distribution and assignment variety

My previous Level 11 playtest revealed a significant problem with call variety.

Out of approximately 50 incoming calls, only nine were from Westbridge:

- Junction Freight floor sweeping: three times.
- Sawyer Lumber grounds cleanup: three times.
- Travel Center pressure washing: once.
- Harvest Foods window cleaning: twice.

Adding more assignments will not solve this problem if the call system continues repeatedly selecting the same small group.

Gameplay and QA must review:

- Maplewood versus Westbridge call distribution.
- Newly unlocked assignment visibility.
- Repeated assignments.
- Repeated customers.
- Variety between job mechanics.
- Bicycle delivery and commercial maintenance distribution.
- Preferred Work interactions.
- Assignment eligibility and fallback behavior.
- Whether every eligible assignment is genuinely reachable through the call system.

Newly unlocked work should receive meaningful exposure while maintaining variety from earlier eligible levels.

Preserve our approved six-level job eligibility window. Do not remove earlier eligible work simply because a player enters a new district.

Conduct a sufficiently large simulated call distribution test and provide the results by district, customer, assignment, mechanic and unlock level.

The objective is not simply to have hundreds of assignments in the game files. Players must actually experience that variety.

## 8. Development priorities

Proceed with the following work without unnecessary delays.

**Priority 1 — Immediate playable content**

- Complete timing and QA for Checkpoint 1's eight assignments.
- Integrate the remaining 19 Wave A assignments.
- Complete the three additional window assignments.
- Continue the 51 assignments for approved new customers.
- Continue the 20 maintenance assignments for the four customers moving into Level 11.

This represents the existing 101-assignment expansion.

**Priority 2 — Bicycle deliveries**

Begin implementing Level 11 bicycle deliveries using existing mechanics.

Develop Level 12 commercial courier rounds in parallel where practical.

**Priority 3 — Level 12 commercial operations**

Complete the inventory and mechanics review, then begin implementing assignments that can reuse existing systems.

We do not need to finish all Level 11 assignments before beginning Level 12 development.

**Priority 4 — Vehicle safety and Studio checks**

Resolve the 13 outstanding Studio checks and continue developing the vehicle safety system required to release the 40 held assignments.

**Priority 5 — Progression and balancing**

Implement the revised XP thresholds with existing-player safeguards.

Measure assignment durations, travel, cash earnings, XP earnings and actual progression times.

**Priority 6 — Integration and testing**

Integrate completed and tested assignments into Grind Line Test in manageable batches so I can continue playtesting while the departments work on additional content.

Coordinate Studio access, saves, testing and publication through Executive Development.

Do not wait for the entire expansion to be completed before making tested content available to me.

## 9. Department coordination

Executive Development should distribute this directive to:

- Gameplay & Career Progression.
- World Development.
- Transportation & Logistics.
- Quality Assurance.
- UI/UX & Phone Development.

Update the master roadmap, departmental checklists and consolidated job inventory.

The revised XP thresholds supersede previous requirements. The Enterprise Center grounds remain deferred. Previously approved rules regarding travel allowances, customer bonuses, player-data protection and job eligibility remain unchanged.

Do not introduce a separate travel allowance or new-customer bonus.

## 10. Executive reporting

Please return a consolidated implementation report containing:

1. Reconciled Level 11 and Level 12 unique assignment totals.
2. Assignments currently playable.
3. Assignments built but awaiting integration.
4. Assignments that can be implemented with existing mechanics.
5. Assignments requiring new mechanics.
6. Outstanding vehicle safety and Studio checks.
7. Revised XP and pay balancing framework.
8. Call distribution testing results.
9. Content ready for my next private playtest.
10. Genuine blockers or decisions requiring my approval.

Please focus on completing the actual development work rather than repeatedly revising schedules or requesting approval for routine implementation details.

If additional time is needed to complete the game properly, that is acceptable. Quality, gameplay variety, progression, performance and player experience remain the priorities.

Proceed with the approved work.
