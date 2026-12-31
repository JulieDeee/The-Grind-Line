# Fixes from Julie's play: yellow spots, watering, weeds (2026-12-31)

*(Gameplay Development. Julie's words are in `docs/world/APPROVALS_2026-12-31.md`, item 12. In Studio's Edit, not saved. Every figure here was measured in Studio, on the iPhone 17 Pro screen.)*

## What's different

| | Before | Now |
|---|---|---|
| **Yellow spot** | on the nearest weed or window almost from the start | only on the last two, one at a time, with a small ring (3.6 studs; it was 10, as big as a flower bed) |
| **Work that's far off** | a pin on one piece of it | a gold trail to the area, with no pin or ring, once the nearest work is more than 24 studs away. It goes off within 16 |
| **Watering a bed that's planted already** | only the dry soil darkened, then faded after 4 seconds | the plants start a little small and drooping, and grow to their own size as they're watered. The wet soil stays dark until the step is done |
| **A weed, from reaching it to its being gone** | 1.3 to 1.4 s on average in most gardens, up to 6.5 s | 0.16 s on average, 0.27 s at most |
| **Maplewood's gardening** | 21 to 33 leaves and plants came back after a quick player had done them | none come back |
| **The Academy's stairs** | the gold trail ran through the railing | it goes up both flights and round the landing |

**Why the weeds were slow:** since 24 December the gardens' weeds were pulled one a second, so the others in reach stood there waiting their turn. The fade itself was only a third of a second.

**The plants come back exactly as the map has them.** In the herb garden all 216 were back at their own size and place after cancelling halfway, and all of them after finishing. Only the worker sees them droop.

## The flower-bed jobs are shorter now

| Job | Level | Pay stands for | Before | Now | Change |
|---|---|---|---|---|---|
| Linden Court Apartments: Flower Beds | 15 | 120 s, $250 | 105 s | **55 s** | −50 s |
| Dealership Gardens | 13 | 105 s, $220 | 93 s | **56 s** | −37 s |
| Linden Court Townhomes: Front Gardens | 15 | 120 s, $250 | 104 s | **68 s** | −36 s |
| Commerce Way Beds | 14 | 105 s, $220 | 111 s | **about 75 s** | about −36 s |
| Welcome Sign Garden | 14 | 120 s, $250 | 113 s | **80 s** | −33 s |
| Herb Garden Care | 13 | 90 s, $190 | 87 s | **57 s** | −30 s |
| Commons Flower Beds | 13 | 135 s, $280 | 101 s | **77 s** | −24 s |

- **How they were timed:** the same test walker before and now, less any time it lost. It never stops to look, so a player takes longer.
- **Commerce Way Beds is reckoned,** not timed to the end: the walker got stuck at the birches both times. 111 s is its time from 29 December.
- **Pay, XP and the work stay as they are.** Julie, 2026-12-31: "keep the pay for the flower jobs" (`docs/world/APPROVALS_2026-12-31.md`, item 17).
- **The shortest time each of the seven may take went down too,** to 25 to 35 s (it was 40 to 60). Otherwise a quick player would finish and then have to wait.
- **The rest didn't get shorter by these fixes.** Now, against the time on record: Willow Yard One 102 s (83), Willow Yard Two 78 s (73), Community Center Grounds 239 s (222), Junction office windows 106 s (89), Academy Inside 76 s (78). Today's walker takes a longer way than the one on record, on the mowing and the windows: the windows took it 114 s before the fixes. Sawyer's litter went from 35 to 31 s, and Maplewood's gardening takes 37 to 44 s (32 before, when pieces came back).

**The choices Julie had: A was chosen**

| | Choice | What it means |
|---|---|---|
| **A, chosen** | **Leave pay and work as they are** | Nothing Julie approved is cut. These seven pay the best for their time at Levels 13 to 15 |
| B | Give the beds more to plant and water | The time comes back without waiting. 15 to 33 more new flowers in each garden, for Julie to see first, and a new timing |
| C | Pay by the new times | $125 or $155 each. A cut to live jobs |

| Job | Today | B: new flowers, today to then | C: pay and XP by the new time |
|---|---|---|---|
| Linden Court Apartments: Flower Beds | $250 / 185 | 0 to 33 | 60 s, $125 / 110 |
| Dealership Gardens | $220 / 165 | 9 to 34 | 60 s, $125 / 110 |
| Linden Court Townhomes: Front Gardens | $250 / 185 | 0 to 26 | 75 s, $155 / 130 |
| Commerce Way Beds | $220 / 165 | 0 to 15 | 75 s, $155 / 130 |
| Welcome Sign Garden | $250 / 185 | 11 to 31 | 75 s, $155 / 130 |
| Herb Garden Care | $190 / 150 | 12 to 29 | 60 s, $125 / 110 |
| Commons Flower Beds | $280 / 205 | 0 to 29 | 75 s, $155 / 130 |

- **More weeds can't do it.** They go so fast now that each garden would need 100 to 250 more.
- **B's counts are worked out,** at about a second to plant one and a second to water it. Whether the beds have that much bare soil hasn't been looked at. They're planted already, so it may look crowded.

## For QA: the same six

| Job | Look for |
|---|---|
| **Herb Garden Care** (Ms. Moretti, 13) | no yellow spot until two weeds are left; the herbs grow as they're watered; afterwards the bed looks as it did before |
| **Commons Flower Beds** (Ms. Tran, 13) | the same over eight beds; a trail with no ring leads on to a bed that's far off |
| **Grounds Gardening** (Mrs. Foster, 6) | no pulled weed, planted flower or watered one comes back |
| **Junction office windows** (Mr. Hayes, 11) | no spot on a window until two are left; "9 of 14 windows" still counts on the card |
| **Academy Inside** (Mrs. Ingram) | no spot on dust until the last two; then the trail out to the windows; and the trail on the stairs |
| **Sawyer staff lot litter** (Mr. Sawyer, 11) | no spot until two pieces are left; "9 pieces left" still counts |

Also: cancel Herb Garden Care halfway through the watering, and look at the bed again.
