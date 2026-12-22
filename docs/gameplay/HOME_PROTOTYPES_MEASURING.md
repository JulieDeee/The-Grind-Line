# Measuring the three home prototypes, before any copies

Prepared by Quality Assurance, 2026-12-19, for your direction: reliable phone performance figures
before large numbers of new homes are copied (Executive Development's message, 2026-12-19
evening). **Partly run:** Residential's first checkpoint of the re-planned homes, with QA's check of
it, is in the results (2026-12-21). The baseline, frame time, the copy test and the phone readings
are still to come.

## What's measured, and when

The three prototypes are in `tools/westbridge-build/Residential.luau`, built one at a time in
Grind Line Test:

| Prototype | What it is | The plan's budget for it |
|---|---|---|
| **Townhome 1** (TH-1) | LindenCourt01, the north row's west end | About 250 parts (4,000 for the 16 townhomes) |
| **Small home 1** (SH-1) | WillowCrescent1, the craftsman, the crescent's first | About 700 parts (6,300 for the 9 small homes) |
| **Apartment block A** | Five AP-1 flats, the core, the bike room and the grounds | About 1,800 parts (3,600 for the two blocks) |

These are the plan's totals divided per home ([WESTBRIDGE_RESIDENTIAL_PLAN.md](../world/WESTBRIDGE_RESIDENTIAL_PLAN.md),
section 5). Gardens have 2,000 parts in all, and each lot's planting has at most 30,000 triangles.
The district has about 40 lights, none casting a shadow.

**For each prototype, in this order:**
1. **A baseline,** before it's built, in Studio and on your phone, at the same places (below).
2. **The prototype,** read at those places once it's built.
3. **One copy,** in a measuring playtest only, to show what each further home adds.
4. **A projection** of all the copies, from 2 and 3.
5. **Your decision** to copy, or to optimise first.

Everything is measured on three things you asked for: **memory, frame time and draw calls**. Studio
adds triangles, parts and lights.

**Draw calls come from Studio only.** The phone's Performance Stats shows memory, CPU, GPU and
ping, but no draw calls. The phone gives the frame time and memory that count for players.

**The memory cost reaches everywhere.** Streaming keeps everything within 3,000 studs loaded, which
is all of Westbridge and Maplewood. So the homes' memory shows at every spot, not only near them.
That's why two far spots are read too.

## The places

The Studio views are Residential's own (`Residential.VIEWS`, fed to `PerfViews.luau`). Each phone
spot is where its view's camera stands. Exterior views only on the phone: the first build keeps
the doors closed.

| Spot | Studio view (camera → looking at) | On the phone |
|---|---|---|
| H1 | Townhome 1 from the courtyard (−556.5, 7, −972 → −556.5, 12, −1,000) | Stand in the townhome courtyard, in front of townhome 1 |
| H2 | Townhome 1 from Market Street (−556.5, 7, −1,034 → −556.5, 14, −1,020) | Market Street, behind townhome 1 |
| H3 | Small home 1 from the crescent | Willow Crescent, in front of small home 1 |
| H4 | Apartments A from the courtyard | The apartment courtyard, facing block A's entrance |
| H5 | Apartments A from Market Street | Market Street, in front of block A |
| H6 | **New, for Residential to add:** the district from the Loop, at Market Street, looking east along it with all three prototypes in view | The Loop at Market Street, looking east |
| F1 | (memory only) | The Boulevard at Gateway Drive: reading 5 in the playtest script |
| F2 | (memory only) | Maplewood Apartments' front door: point A in the repeat-route test |

The interior views (the townhome's living room, hall and main bedroom; the small home's living
room, hall and garden; the apartments' lobby and flat A2) are read in Studio as Residential planned.
Interiors are measured again on the phone once there are any.

## In Studio (Residential's measuring playtest, at the end of its turn)

Residential runs it, as each building department does (performance guide, "How to run it"). One
playtest is started for the measurement and then stopped. Never one you're playing. It changes
nothing in the place.

**1. Counts, in edit mode:** `Residential.measure()`.
- Parts, merged parts, MeshParts, and parts casting shadows.
- Lights, and lights casting shadows: there must be **none**.
- Also: unique mesh ids, textures and SurfaceAppearances, and each lot's planting triangles.
  These show what the copies will share.

**2. Rendering:** `PerfViews.luau` with the Residential views.
- Triangles and draw calls at each view, with shadows listed apart, as in every Westbridge
  checkpoint.
- **The baseline:** the same views read before the prototype is built, with the greybox still in
  place. A view's cost is then its reading minus its baseline.

**3. Memory:** the player's memory by category (textures, meshes, parts, physics, instances), at the
baseline and after. Studio's totals include the editor and the server, so they're compared only
with other Studio readings.

**4. Frame time:** Studio's frame time at H1 to H6, at the baseline and after. This is for
comparison only, like the clothing benchmark's (R-A in the master checklist).

**5. The copy test, in the same playtest:**
- Copy the prototype onto its next lot: townhome 2's place, small home 2's, or block B's place for
  block A.
- Read the views again, then stop the playtest. Nothing is saved.
- **What a copy adds:**
  - triangles and draw calls at each view;
  - memory by category.
- **What it shows:** if the copy adds draw calls close to the prototype's own, its pieces aren't
  shared and drawn together. That's fixed before copying (below).

**6. The projection:**
- the prototype's cost, plus what a copy adds times the remaining homes: 15 more townhomes, 8 small
  homes, and block B;
- compared with the plan's budget, and with the guide's reference points: about 800,000 triangles
  and 600 draw calls a view, without shadows, is roughly where most devices hold 60 frames a
  second.

**7. Recorded:**
- in the performance guide's results, as a checkpoint;
- under "Next save", with the builder's checksum, as usual.

## On your phone (Grind Line Test)

**The baseline, once, before the first prototype is published** (about 10 minutes). Do it on the
build that's live then. Fresh join, Off duty, phone down, no Test sites, as in the repeat-route
test.
- At each spot, stand still for 10 seconds, then write down the Performance Stats bar: Mem, CPU,
  GPU and Ping. FPS = 1000 ÷ the larger of CPU and GPU.
- At H6, open the Developer Console's Memory tab as well, and write the total and the largest
  lines.

**After each prototype is published:** the same spots in the same order, the same way. Then ride
away to F1 and back to H6 once more.
- **Good:**
  - **Frame rate:** 30 FPS or better at every spot (the playtest script's standard), and no clear
    drop from the baseline at the same spot.
  - **Memory:** it rises, by the prototype's share. It's back near the same figure when you return
    to H6 (it levels off, as in the repeat-route test).
  - **Nothing pops in** close by as you ride up, and no stutter as each home comes into view.

## What decides whether to copy

After each prototype, Residential sends the readings to Executive Development, and QA checks they're
complete and comparable: the same views, spots and order as the baseline. They go to you with the
prototype's review.
- **Within budget, and the phone readings good:** copy, on your approval.
- **Over budget, or the phone readings not good:** optimise the shared pieces first, then measure
  the prototype again:
  - shared meshes, materials and textures;
  - details combined into fewer parts.
- **If it still doesn't fit,** the plan's own order applies:
  1. the apartment blocks stay greybox until there's room;
  2. then the backs and sides of the homes get one window panel a floor. The fronts stay as
     approved.
- **Never, to improve a number, without your approval:**
  - removing or thinning trees, landscaping or furniture;
  - turning off tree-line or other approved shadows;
  - changing the lighting;
  - lowering the graphics quality.

**After each type is copied:** the same Studio views and phone spots once more, compared with the
projection. QA proposes that a difference of more than about a tenth is looked into before the next
type is copied.

## Results

**Residential's first checkpoint: the re-planned homes** (2026-12-21, 12ac, main 4d3ea93, not
saved). Residential read it in two playtests of one Studio turn: the old prototypes, then townhomes
1–4, house 1 and block A rebuilt to Julie's approved plans. QA read the counts again in edit mode,
and the 17 residential views again in a fresh playtest of its own: the same views, in the same
order, each settled 2.5 seconds of game time. The whole checkpoint is in the performance guide
(WESTBRIDGE_PERFORMANCE_GUIDE.md, "Residential: the re-planned homes rebuilt").

**Not read yet,** so the decision in "What decides whether to copy" isn't due:
- **The baseline** (the greybox, before any prototype) was never read: the prototypes were built
  before measuring began. The old prototypes' reading stands in for it below, so each difference is
  the re-plan's, not a home's whole cost.
- **Frame time** wasn't read: Studio behind other windows runs slowly, so its frame time means
  nothing here.
- **The copy test, and the projection by views,** weren't run. They come with townhomes 5–7. The
  projection below is by parts only.
- **Planting triangles** weren't read (it takes a triangle reading lot by lot).
- **The phone:** nothing yet. The readings come after Julie publishes the re-planned homes.

**Studio counts** (`Residential.measure()`; Residential's and QA's the same):

| Prototype | Parts (merged, meshes) | Casting shadows | Lights (with shadows) | Unique meshes | Textures | Planting triangles | Within budget? |
|---|---|---|---|---|---|---|---|
| Townhome 1 | 580 (9, 26) | 520 | 14 (0): 13 room lights and the lantern | 7 | 7 | Not read | **No:** about 572 a townhome against about 250 (its stair is 139 parts, its shell 269) |
| Small home 1 | 604 (42, 56) | 493 | 12 (0): 11 room lights and the porch's | 10 | 16, and 39 SurfaceAppearances | Not read | Yes: 604 against about 700 |
| Block A | 1,494 (36, 64) | 1,270 | 49 (0): 8 room lights a flat | 13 | 16, and 2 SurfaceAppearances | Not read | Yes: 1,494 against about 1,800 |

- **Townhomes 2–4:** 568, 568 and 573 parts (8 merged and 23 meshes each), 508, 508 and 513
  casting shadows, 14 lights each, none casting a shadow. All four use the same 7 meshes, so the
  copies share them.
- **Residential in all:** 4,387 parts (4,532 before), 3,812 casting shadows, 117 lights, none
  casting a shadow.
- **The projection by parts** (Residential's; corrected 2026-12-22: it was first compared with
  13,900, the plan's budget without its 2,000 for gardens, though our counts include the gardens):
  about 16,400 against the plan's 16,000 or so, some 3% over. Without the gardens, the buildings
  come to about 13,800 against 13,900, and the gardens to about 2,700 against 2,000. The townhomes
  are over their share, about double: 14 at about 494 come to 6,900, against 4,000 for 16. The
  houses (4,100 against 6,300) and the blocks (2,700 against 3,600) make up for them.

**Studio views** (triangles / draw calls; shadows aren't compared, because the sun's shadow map isn't
redrawn at every reading):

| View | Baseline (the old prototypes) | Prototype (Residential's; QA's repeat) | Plus one copy | What a copy adds | Projected, all copies |
|---|---|---|---|---|---|
| H1 Townhome 1 from the courtyard | 85,568 / 42 | 47,358 / 29 (47,358 / 29) | Not run | Not run | Not run |
| H2 Townhome 1 from Market Street | 119,466 / 223 | 117,555 / 223 (117,452 / 220) | Not run | Not run | Not run |
| H3 Small home 1 from the crescent | 145,527 / 95 | 141,931 / 98 (141,931 / 98) | Not run | Not run | Not run |
| H4 Apartments A from the courtyard | 282,310 / 128 | 280,660 / 128 (280,660 / 128) | Not run | Not run | Not run |
| H5 Apartments A from Market Street | 41,795 / 189 | 41,790 / 188 (41,786 / 188) | Not run | Not run | Not run |
| H6 The district from the Loop | 301,814 / 213 | 303,880 / 213 (303,989 / 214) | Not run | Not run | Not run |

- **The interior views** match too (Residential's, where it differs, in brackets):
  - townhome 1: living room 6,656 / 27; hall and stair 16,363 / 79 (16,362 / 78); kitchen 3,488 /
    25; main bedroom 1,574 / 22 (1,575 / 23);
  - small home 1: porch 42,868 / 91; living room 6,420 / 31; hall and stair 4,648 / 35; back garden
    49,298 / 107;
  - block A: entrance 111,982 / 83; lobby 18,767 / 56 (18,768 / 57); flat A2's living room 32,455
    / 121 (32,456 / 122).
- **Complete and comparable** for what was read: the same views, the same order and the same
  settling. QA's repeat is within 0.1% of Residential's at every view. The largest differences are
  at H2 (103 triangles and 3 draw calls fewer) and H6 (109 triangles and 1 draw call more), well
  inside the tenth this plan allows.
- **Every view is far under the guide's reference** (about 800,000 triangles and 600 draw calls). The
  heaviest is H6.

**Studio memory and frame time** (comparison only):

| | Baseline (the old prototypes) | Townhome 1 | Small home 1 | Block A | Plus one copy each |
|---|---|---|---|---|---|
| Memory, MB: textures, mesh parts, physics parts | 261, 45, 440 | All three, read together: 255, 44, 448 (QA's repeat: 256, 46, 447) | Read together | Read together | Not run |
| Frame time at H6 (ms) | Not read | Not read | Not read | Not read | Not run |

- **Studio's total memory isn't compared:** it includes the editor and changes from one playtest to
  the next (Residential's 2,594 and 3,005 in one turn, QA's 948 in a fresh one).
- **Lights streamed in:** 696, 43 of them casting shadows, none residential. QA's repeat matches
  Residential's.

**Phone** (Mem MB / CPU ms / GPU ms / FPS / Ping). No figures. Julie's phone check on version 119
passed on her word (2026-12-22, relayed by Residential): completed and approved, with no readings
or problems sent (RESIDENTIAL_MOBILE_AND_ACCESSIBILITY_TESTS.md, section 4).

| Spot | Baseline (build …) | After townhome 1 (build …) | After small home 1 (build …) | After block A (build …) |
|---|---|---|---|---|
| H1 | | | | |
| H2 | | | | |
| H3 | | | | |
| H4 | | | | |
| H5 | | | | |
| H6 | | | | |
| F1 (memory) | | | | |
| F2 (memory) | | | | |
| H6 again, after F1 | | | | |

Write the phone model, Wi-Fi or mobile data, and the battery level at the top, as in the other
sheets.
