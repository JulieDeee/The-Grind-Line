# Westbridge performance guide (from 2026-12-16)

How Westbridge's cost is measured at every checkpoint, so each building's report covers
**geometry, memory, draw calls and lighting**, not only part counts (asked 2026-12-16). The same
views and the same script are used every time, so the numbers can be compared from one checkpoint to
the next.

## When

- After each major building or area, before it goes to you for review, and with every checkpoint
  line in MILESTONE_12_3_PLAN.md (section 7).
- On your phone, in the published Grind Line Test, at milestones (the measure that counts for
  players).

## What is measured

| What | How | Where it runs |
|---|---|---|
| **Geometry: parts, meshes and lights** | Counted for Westbridge, the whole map, Commerce Park and each building (inside and outside) | Studio, edit mode |
| **Rendering: triangles and draw calls** | `SceneAnalysisService`, at the fixed views below. Each render pass is listed (solid, glass, terrain, signs). **Shadows are listed apart**: the engine draws them, and the approved shadows (tree line included) stay | Studio playtest, the player's side, with `tools/westbridge-build/PerfViews.luau` |
| **Memory** | The player's memory by category: textures, meshes, parts, physics, instances, terrain, interface, scripts | The same playtest. **Studio's totals include the editor and the server**, so they are for comparison between checkpoints only. Real figures come from the phone (below) |
| **Instances** | What every player downloads, by kind (parts, meshes, models, values, animation data) | The same playtest |
| **Lighting** | Lights by type, and how many **cast shadows**: a shadow-casting light costs a shadow map every frame, a plain one very little | Edit mode and the playtest |
| **On your phone** | Frame rate and memory at the same places, from the Developer Console (F9 on a computer; on a phone, type `/console` in chat), Memory tab | The published Grind Line Test |

**Reference points (context, not pass or fail):** about **800,000 triangles and 600 draw calls**,
not counting shadows, is roughly where most devices hold 60 frames a second. Draw calls matter
more than triangles. For comparison, Maplewood's views in Milestone 4G
([PERFORMANCE_4G.md](PERFORMANCE_4G.md)), shadows included: Oak Ln 28.2M triangles and 3,999
draw calls; Main Street 20.9M and 1,831; the park 22.4M and 1,174.

## The fixed views

Camera height about eye level unless noted. Each new building adds two views: its entrance and
inside its warehouse.

| View | Camera | Looking at |
|---|---|---|
| Service Road, the docks | −400, 8, −665 | −400, 6, −540 (south down the road between the two rows) |
| Commerce Park from above | −250, 80, −520 | −400, 0, −640 |
| Harvest warehouse | −462, 7, −600 | −530, 6, −606 |
| Brightwater entrance | −224, 7, −603 | −290, 6, −603 |
| Brightwater warehouse | −279, 7, −600 | −330, 6, −606 |
| Star Laundry entrance | −262, 7, −446 | −262, 6, −480 (north from Gateway Drive to the office front) |
| Star Laundry wash floor | −299, 8, −503.5 | −322, 4, −506 (the clean side, along the washers) |
| Copper Spoon entrance | −578, 7, −704 | −532, 6, −704 (east from the parking lot to the front door) |
| Copper Spoon kitchen hall | −466, 8, −711 | −500, 4, −708 (west along the kitchen hall, from the dish room end) |
| Copper Spoon tasting room | −510.5, 7.6, −716.6 | −521, 3, −723 (the tasting table, from the pastry window end; since version 35) |
| Copper Spoon event studio | −521.2, 7.8, −694.2 | −527, 3.2, −684 (the sample table and the dessert table; since version 35) |
| Sawyer entrance | −504, 7, −772 | −504, 6, −810 (north from Commerce Way to the porch; since version 39) |
| Sawyer warehouse | −456, 8, −812 | −476, 4, −840 (the racking and the staging lanes; since version 39) |
| Sawyer timber shed | −518, 8, −866 | −560, 4, −862 (west along the drive-through lane under the shed; since version 39) |
| Lakeside entrance | −266, 7, −768 | −266, 6, −730 (south from Commerce Way to the canopy; since version 43) |
| Lakeside warehouse | −289, 9, −721 | −335, 4, −690 (the racks, storage and staging lanes, from the table storage end; since version 43) |
| Lakeside showroom | −264, 7.5, −726 | −277, 3, −714 (the wedding display, from the entrance; since version 43) |
| Lakeside planning studio | −262, 17, −715 | −276, 13, −722 (the planning table and the materials board, upstairs; since version 45) |
| Junction entrance | −252, 7, −772 | −252, 6, −800 (north from Commerce Way to the forecourt and the counter; since version 48) |
| Junction warehouse | −284, 9, −809 | −245, 4, −842 (across the dock aisle, racks and sort floor from the drivers' room corner; since version 48) |
| Junction truck court | −385, 10, −828 | −300, 4, −830 (east from the Service Road's arm to the four docks; since version 48) |
| Junction control room | −227.6, 19.3, −813.4 | −237, 12.5, −820.5 (the control desks and the window over the sort floor, upstairs; since version 48) |
| Town line from Maplewood | 10, 7, −215 | 14, 4, −300 (south along Maple Ave into Westbridge Boulevard, over the joined sidewalks; since version 49) |
| Gateway Drive's west end | −540, 7, −432 | −610, 2, −438 (west to the finished road end and its planting; since version 49) |

## How to run it

1. **Counts (edit mode):** parts, meshes and lights, with how many cast shadows, for Westbridge,
   the whole map, `Westbridge.CommercePark` and each building. Interiors are their `Interior`
   section.
2. **Rendering, memory and instances:** start a playtest, then run `PerfViews.luau` on the player's
   side. It waits for the world to load, moves the camera through the views (1.5 seconds each),
   reads each one, then puts the camera back. It changes nothing in the place.
3. **Stop the playtest** (only one started for the measurement; never one you are playing).
4. Add a checkpoint line to MILESTONE_12_3_PLAN.md (section 7) and the results table below. Report
   them with the building's review.

**Never, to improve a number, without your approval:** removing or thinning trees, landscaping or
furniture; turning off tree-line or other approved shadows; changing the lighting; lowering the
graphics quality. The quality level is never set by a script.

**Light effects run only near the player.** Westbridge's particle effects carry the tag
`NearOnlyEffect`. The game switches them off beyond 300 studs (Config/Scenery `NearOnly`, run by
SceneryController, the fountain's method). Star Laundry's steam is the first. New effects use the
same tag.

## Results

### Residential: the re-planned homes rebuilt (2026-12-21, 12ac, after version 116)

Read by Residential in two playtests of one Studio turn, stopped before any save: the residential
views (`Residential.VIEWS`, the measuring plan's H1–H6 among them;
docs/gameplay/HOME_PROTOTYPES_MEASURING.md), first with the old prototypes, then after rebuilding
townhomes 1–4, house 1 and block A to Julie's approved plans ("floor plans are approved"). Each view
settled 2.5 seconds of game time. This is the first residential checkpoint: Julie asked on
2026-12-20 for the residential performance to be measured as the buildings go in, not only
prototype by prototype.

| Home | Parts before → after | Casting shadows | Lights (casting shadows) |
|---|---|---|---|
| Townhomes 1–4 (LindenCourt01–04) | 2,297 → 2,289 (about 572 each) | 2,109 → 2,049 | 4 → 56 (0): 13 room lights each and the lantern |
| House 1 (WillowCrescent1) | 676 → 604 | 576 → 493 | 1 → 12 (0): 11 room lights and the porch's |
| Block A (five flats) | 1,559 → 1,494 | 1,335 → 1,270 | 49 → 49 (0): 8 room lights a flat |
| **Residential in all** | **4,532 → 4,387** | **4,020 → 3,812** | **54 → 117 (0)** |

The room lights are off until the player whose character is inside switches them on
(InteriorController), so at most one home's (8 to 13) are lit on a player's screen.

| View | Triangles before → after | Draw calls before → after |
|---|---|---|
| H1 Townhome 1 from the courtyard | 85,568 → 47,358 | 42 → 29 |
| H2 Townhome 1 from Market Street | 119,466 → 117,555 | 223 → 223 |
| Townhome 1 living room (the old camera) | 9,986 → 832 | 25 → 18 |
| Townhome 1 hall and stair | 16,614 → 16,362 | 74 → 78 |
| Townhome 1 main bedroom (the old camera) | 5,176 → 866 | 22 → 19 |
| H3 Small home 1 from the crescent | 145,527 → 141,931 | 95 → 98 |
| Small home 1 porch | 42,825 → 42,868 | 89 → 91 |
| Small home 1 living room | 5,482 → 6,420 | 26 → 31 |
| Small home 1 hall and stair | 3,136 → 4,648 | 28 → 35 |
| Small home 1 back garden | 50,434 → 49,298 | 111 → 107 |
| H4 Apartments A from the courtyard | 282,310 → 280,660 | 128 → 128 |
| Apartments A entrance | 111,934 → 111,982 | 83 → 83 |
| Apartments A lobby | 18,504 → 18,768 | 55 → 57 |
| Flat A2 living room | 40,535 → 32,456 | 126 → 122 |
| H5 Apartments A from Market Street | 41,795 → 41,790 | 189 → 188 |
| **H6 The district from the Loop at Market Street** | **301,814 → 303,880** | **213 → 213** |

- **Townhome 1's rooms, refitted views** (after only; the builder's views since this checkpoint):
  living room 6,656 / 27, kitchen 3,488 / 25, main bedroom 1,575 / 23; from the courtyard's middle
  (−556.5, 7, −963) 113,225 / 52. The old living room and bedroom cameras now face the new
  partition in front of the stair, which is why they read so low. H1 reads lower because the deeper
  fronts fill more of its view.
- **Every view is far under the guide's reference** (about 800,000 triangles and 600 draw calls).
  The heaviest is H6, at 303,880 and 213.
- **Shadows aren't compared:** the sun's shadow map isn't redrawn at every reading, so several
  views read 0 one time and millions the next (before: 0 to 10.8M; after: 0 to 8.6M).
- **Client memory** (Studio, with the editor): the categories are steady (before → after, MB):
  physics parts 440 → 448, graphics textures 261 → 255, graphics parts 55 → 54, mesh parts 45 → 44,
  Lua heap 891 → 883, instances 183 → 184, terrain 38, GUI 52. Studio's total rose (2,594 →
  3,005) outside these categories, the second playtest of the turn. 100,964 → 100,936 instances on
  the client.
- **Lights streamed in:** 633 → 696, the 63 new room lights exactly; 43 casting shadows before and
  after, none of them residential.
- **Frame time** wasn't read: Studio behind other windows runs slowly, so its frame time means
  nothing here. The phone readings come after Julie publishes.
- **The projection, by parts** (corrected 2026-12-22: it was first compared with 13,900, the plan's
  budget without its gardens, though our counts include them). The plan's budget is about 16,000 in
  all, 2,000 of it gardens. Ours, gardens included: 14 townhomes at about 572, 8,000; 9 houses at
  about 604, 5,400; 2 blocks at 1,494, 3,000. **About 16,400, some 3% over.** Block B is counted as
  a copy of block A, though its flats are bigger and its plan isn't drawn yet. Without the gardens
  (garden and terrace, lot, grounds):

  | | Ours | The plan |
  |---|---|---|
  | Townhomes | 6,900 (14, about 494 each) | 4,000 (16, about 250 each) |
  | Houses | 4,100 (9, 460 each) | 6,300 |
  | Blocks | 2,700 (2, 1,355 each) | 3,600 |
  | **The buildings** | **13,800** | **13,900** |
  | Gardens | 2,700 | 2,000 |

  The townhome alone is over its share, about double (its stair is 139 parts and its shell 264). The
  houses and the blocks make up for it.
- **The rebuild itself costs little to draw:** the district view changed by 2,066 triangles and no
  draw calls. The copy test (the measuring plan's step 5: what one more copy adds) wasn't run in
  this turn. It comes before any more townhomes are built, in a measuring playtest.
- **Nothing was changed** to make these readings. The tree lines stay on.

### Repeat-route test, Studio run 1 (2026-12-19, version 91; roadmap Q-T11)

Run by Executive Development in one Studio playtest, before saving version 91. The route, points
and steps are QA's (docs/gameplay/REPEAT_ROUTE_TEST.md). A Studio run is compared only with another
Studio run (run 3, at the content freeze), never with a phone run.

**Result: normal loading. Nothing piles up lap after lap.**
- **Server:** the instance count at point A was **77,037 after laps 2, 3 and 4**, identical each
  time, with one vehicle in the world (the parked bike).
- **The pickup:** each spawn added **96 instances**, and Remove took **all 96** away (+0 after
  every lap).
- **Client:** the instance counts move with streaming, up and down, with no direction:
  - at B: 77,990, 78,027, 77,990;
  - at A: 79,334, 82,730, 79,634, 81,824.
- **Memory by category, lap 0 → lap 4:**

  | Category | Lap 0 | Lap 4 |
  |---|---|---|
  | Lua heap | 1,034 | 1,036 |
  | Parts | 401 | 401 |
  | Scripts | 285 | 285 |
  | Textures | 234 | 237 |
  | Instances | 182 | 183 |
  | GUI | 73 | 68 |
  | Graphics parts | 54 | 54 |
  | Mesh parts | 47 | 49 |
  | Terrain | 46 | 47 |
  | Sounds | 37 | 38 |

  The Lua heap moved between 1,003 and 1,112 MB along the way, with no direction (garbage
  collection).

**Point A (Maplewood Apartments' sidewalk), MB:**

| Lap | Clock | Lua heap | Parts | Textures | Mesh parts | Client instances | Server instances |
|---|---|---|---|---|---|---|---|
| 0 | 17:05 | 1,034 | 401 | 234 | 47 | 80,405 | |
| 1 | 17:23 | 1,072 | 400 | 239 | 47 | 79,334 | |
| 2 | 17:40 | 1,029 | 401 | 247 | 47 | 82,730 | 77,037 |
| 3 | 17:47 | 1,112 | 401 | 237 | 48 | 79,634 | 77,037 |
| 4 | 17:55 | 1,036 | 401 | 237 | 49 | 81,824 | 77,037 |

**Point B (the Travel Center's truck apron, x 440, z -475), MB:**

| Lap | Clock | Lua heap | Parts | Textures | Mesh parts | Client instances |
|---|---|---|---|---|---|---|
| 1 | 17:20 | 1,021 | 400 | 234 | 47 | 77,990 |
| 2 | | *(lost: the tool call timed out)* | | | | |
| 3 | 17:45 | 1,057 | 399 | 237 | 47 | 78,027 |
| 4 | 17:52 | 1,086 | 400 | 236 | 47 | 77,990 |

**What Studio's figures can't tell:**
- **Total memory** (the whole Studio process: the editor, the server and the client together) swung
  from 1,263 to 3,657 MB. Windows trims a background program's memory, so the total isn't
  comparable lap to lap. The categories above are.
- **Frame times** were 90–140 ms, because Studio ran behind other windows. There was one 5-second
  stall at A1. They say nothing about the game. **Ping** was 1–4 ms (all on this PC).

**How this run differed from the phone script:**
- **Riding:** a script rode the route by moving the character between waypoints on the same roads.
  The bike rides as part of the character.
- **Point B:** on the truck apron. The game won't park a bike there: "No room to park here: it's
  back in the Garage". At point A the bike stays parked.
- **The pickup:** spawned beside the player and removed, but not driven. Its frame figure is
  standing still.
- **The save:** Studio starts a blank save, since API access is off. The testers' panel gave it
  Level 12 and the Cruiser Bicycle, and the player went off duty.
- **The route-check lap:** a first lap, not counted, found that my way into the truck parking
  went through the store. The counted laps go in by Gateway Drive's truck entrance.
- **The bike-turn diagnostic:** it logged the script's turns (entries #1–#62 in that playtest's
  log). They aren't real riding.

### Motor Row complete: Premier Automotive and the whole district (2026-12-18, version 82)

Read by the Motor Row session in its own playtest (stopped before the save), every Motor Row view
in `PerfViews.luau`, letting each view settle before reading it. New: Premier Automotive from Gateway
Drive, its showroom and its lounge. This is the district's audit reading, with all seven
businesses built.

| Area | Parts | Lights | Casting shadows |
|---|---|---|---|
| Westbridge Travel Center | 1,707 | 15 | 0 |
| Westbridge Commercial Motors | 1,161 | 14 | 0 |
| Motor Row Collision & Recovery | 1,584 | 16 | 0 |
| Westbridge Auto Service | 1,373 | 16 | 0 |
| Precision Auto Spa | 1,355 | 16 | 0 |
| Economy Motors | 1,560 | 16 | 0 |
| Premier Automotive | 1,052 (628 without its 8 cars) | 16 | 0 |
| The streets and the Commerce Way crossing | 562 | 0 | 0 |
| **Motor Row in all** | **10,354** | **109** | **0** |

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Travel Center store front | 213,848 | 165 | 11.48M | 677 |
| Travel Center store | 530,979 | 259 | 11.90M | 675 |
| Commercial Motors from the Loop | 178,321 | 141 | 4.70M | 608 |
| Commercial Motors truck shop | 28,930 | 29 | 1.73M | 450 |
| Collision & Recovery from Commerce Way | 1,048,174 | 406 | 19.04M | 685 |
| Collision & Recovery repair bays | 58,755 | 170 | 17.58M | 947 |
| Collision & Recovery yard | 838,036 | 316 | 15.60M | 1,068 |
| Auto Service from Commerce Way | 4,910,694 | 406 | 19.77M | 690 |
| Auto Service repair bays | 107,831 | 209 | 12.32M | 633 |
| Auto Service yard | 2,574,749 | 415 | 14.39M | 811 |
| Auto Spa from the Loop | 705,956 | 164 | 7.38M | 1,072 |
| Auto Spa wash tunnel | 96,737 | 89 | 13.27M | 1,173 |
| Auto Spa detailing bays | 270,436 | 203 | 0 (see below) | 0 |
| Economy Motors from Gateway | 3,263,856 | 710 | 17.53M | 794 |
| Economy Motors sales floor | 527,961 | 303 | 16.78M | 1,272 |
| Economy Motors prep bay | 24,511 | 136 | 12.34M | 887 |
| **Premier Automotive from Gateway** | **1,666,525** | **541** | **14.91M** | **883** |
| **Premier Automotive showroom** | **3,688,170** | **458** | **15.21M** | **937** |
| **Premier Automotive lounge** | **346,765** | **177** | **14.18M** | **913** |

- **What the Premier showroom's view is made of** (parts hidden on the player's side only, then
  put back; nothing saved): with all 8 cars hidden, 3,657,263 (the two plinth cars about 25,000);
  with the interior hidden, 3,607,601 (Premier's interior about 80,000). The rest, about 3.5M, is
  the town seen through the full-height glass: the Commons' trees and Westbridge beyond. Hiding
  the building itself raised the count (6.0M), as more of the town came into view. The site, lot
  and signs made a negligible difference.
- **From Gateway Drive** the 8 cars are about 100,000 of 1.67M (1,562,991 with them hidden).
- **Economy Motors from Gateway** read 3.26M and 710 here, against 3.13M to 3.14M and 616 to 650
  in version 77: the same view, now with Premier built beside it and its glass, cars and lights
  in the frame.
- **Auto Service from Commerce Way** (4.91M) is the district's heaviest view, as in version 67: it
  looks west down Commerce Way over the town and the Commons' trees.
- **The Auto Spa detailing view's 0 shadow triangles** is odd (the other indoor views read 1.7M to
  17.6M). On the list for the next coordinated performance audit, with Collision & Recovery's.
- Client memory 3,043 MB in Studio (with the editor): Lua heap 1,017, graphics textures 202,
  physics parts 359, graphics mesh parts 42, graphics parts 50, terrain 40, GUI 63. 92,641
  instances on the client.
- 558 lights streamed in, 43 casting shadows, none of them Motor Row's.
- **The shadow pass** is the sun's: the tree lines stay on.
- **Nothing was changed** to make these readings.

### Motor Row: Economy Motors (2026-12-18, versions 76 and 77)

Read by the Motor Row session in its own playtests (stopped), each view twice, settling 2 seconds
before each reading; the passes agreed. New in `PerfViews.luau`: Economy Motors from Gateway Drive,
its sales floor and its prep bay. Read first in version 76 as built, then again in version 77 after
the planting was spaced to the planting budget (below).

| Area | Parts | Lights | Casting shadows |
|---|---|---|---|
| Economy Motors | 1,560 (768 without its 15 cars) | 16 | 0 |
| Motor Row in all | 9,302 | 93 | 0 |
| Westbridge in all | 33,639 | 413 | 0 |

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Economy Motors from Gateway | 3,126,724 to 3,142,714 (3,278,914 as first planted) | 616 to 650 (661) | 17.0M | 712 |
| Economy Motors sales floor | 527,962 | 303 to 304 | 16.2M | 1,005 to 1,018 |
| Economy Motors prep bay | 20,869 | 135 | 12.0M | 785 |
| Auto Spa from the Loop (comparison, version 76) | 705,944 to 706,216 | 164 to 165 | | |
| Commercial Motors from the Loop (comparison, version 76) | 178,894 | 144 | | |

- **What the Gateway view is made of** (version 76, as first planted; parts hidden on the player's
  side only, then put back): Economy Motors itself added about 240,000 triangles and 130 draw calls
  (its 15 cars about 200,000 and 135); the rest is the town beyond it, along Gateway Drive and over
  the Travel Center. Spacing the planting took about 140,000 off the view.
- Client memory 3,137 to 3,334 MB in Studio (with the editor): Lua heap 1,017, graphics textures
  219, physics parts 382 (version 76).
- 542 lights streamed in, 43 casting shadows, none of them Motor Row's. Economy Motors' parts were
  all streamed in.
- About 9 to 21 frames a second in Studio with the editor running. That's not a phone reading.
- **The shadow pass** is the sun's: the tree lines stay on.
- **Nothing was changed** to make these readings; the planting was spaced for the planting budget
  (LANDSCAPING_STANDARD.md), not for a number here.

### Motor Row: Precision Auto Spa (2026-12-18, version 74)

Read by the Motor Row session in its own playtest (stopped), each view twice, settling 2.5 seconds
before each reading; the two passes agreed. New in `PerfViews.luau`: the spa from Loop East, inside
its wash tunnel, and over its detailing bays. Only these and two comparison views were read.

| Area | Parts | Lights | Casting shadows |
|---|---|---|---|
| Precision Auto Spa | 1,355 (1,093 without its 5 cars) | 16 | 0 |
| Motor Row in all | 7,742 | 77 | 0 |
| Westbridge in all | 32,074 | 397 | 0 |

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Auto Spa from the Loop | 706,216 | 165 | 7.1M | 1,078 |
| Auto Spa wash tunnel | 96,749 | 89 | 12.7M | 1,175 |
| Auto Spa detailing bays | 270,572 | 204 | 6.7M | 805 |
| Commercial Motors from the Loop (comparison) | 164,409 | 131 | | |
| Auto Service repair bays (comparison) | 107,831 | 209 | | |

- Client memory 3,127 MB in Studio (with the editor): Lua heap 992, graphics textures 208,
  physics parts 373.
- 526 lights streamed in, 43 casting shadows, none of them Motor Row's. The spa's 1,355 parts
  were all streamed in.
- About 20 frames a second in Studio looking at the spa, with the editor running. That's not a
  phone reading.
- **The shadow pass** is the sun's: the tree lines stay on. The tunnel view's 12.7 million is the
  town beyond its open ends, not the tunnel.
- **Nothing was changed** to make these readings.

### Motor Row: Westbridge Auto Service (2026-12-18, version 67)

Read by the Motor Row session in its own playtest (stopped). This time only the three new views,
two of Collision & Recovery's and the town line; the other views weren't read. New in
`PerfViews.luau`: Auto Service from Commerce Way, inside its repair bays, and over its yard.

| Area | Parts | Lights | Casting shadows |
|---|---|---|---|
| Westbridge Auto Service | 1,369 (1,087 without its 6 vehicles) | 16 | 0 |
| Motor Row in all | 6,381 | 61 | 0 |
| Westbridge in all | 30,713 | 381 | 0 |

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Auto Service from Commerce Way | 4,866,121 | 404 to 414 | 18.1M | 624 |
| Auto Service repair bays | 107,927 | 215 | 12.0M | 626 |
| Auto Service yard | 4,905,071 to 4,933,363 | 454 to 512 | 13.8M | 783 to 906 |
| Collision & Recovery from Commerce Way | 989,587 | 337 | 17.5M | 788 to 880 |
| Collision & Recovery yard | 876,357 | 303 | (0, not drawn at that moment) | |
| Town line from Maplewood | 6,211,210 to 6,211,294 | 683 to 691 | 20.3M | 754 to 772 |

Client memory 3,271 MB in Studio (with the editor); 510 lights streamed in, 43 casting shadows
(none of them Motor Row's).

**What the business itself adds** (hidden on the player's side, part by part):

| Hidden | From Commerce Way | Over the yard | Town line |
|---|---|---|---|
| Its vehicles (6, from the vehicle library) | 34,000 triangles, 25 draw calls | 10,000, 34 | 17,000, none |
| Its planting (56 boxwood, 15 grass clumps) | 168,000, 2 | none | none |
| All of it | the view gets heavier: 9.95M and 1,002 (the building hides the town) | heavier | none (6.24M and 708, within this view's spread) |

- **The yard view looks west** over the Commons to the town: most of its 4.9 million is beyond the
  fence.
- **The town line** reads 683 to 691 draw calls, within version 61's spread (616 to 742). Auto
  Service is outside that camera's view and adds nothing to it.
- **Collision & Recovery from Commerce Way** reads 0.99 million and 337, against 6.2 million and 874
  in version 61, twice in this playtest. Nothing at Collision & Recovery changed. The difference is
  in the town beyond it. It's to be read again with the full set of views at the next measuring
  playtest (Transportation & Logistics' merge "before" set).
  **On the list for the next coordinated performance audit** (asked 2026-12-18): read Collision &
  Recovery from Commerce Way and over its yard several times in one playtest, with the town line
  view beside them, and record which reading holds (0.99 million and 337, or 6.2 million and 874)
  and why they differ. Nothing is to be changed at Collision & Recovery for it.
- **Nothing was changed** to make these readings.

### Motor Row: Collision & Recovery, the Commerce Way corner and the lighter grass (2026-12-18, version 61)

Read by the Motor Row session in its own playtests (stopped), all 34 views of `PerfViews.luau`.
Three are new: Collision & Recovery from Commerce Way, inside its repair bays, and over its yard.
Since version 59: Collision & Recovery built; the Commerce Way corner rounded; the Travel Center's
truck exit shortened; Commercial Motors' ramp moved; the lighter grass at the Travel Center and
Commercial Motors (before and after in [LANDSCAPING_STANDARD.md](LANDSCAPING_STANDARD.md)).

| Area | Parts | Lights | Casting shadows |
|---|---|---|---|
| Collision & Recovery | 1,486 | 16 | 0 |
| The Travel Center (its corner planting added) | 1,707 | 15 | 0 |
| Commercial Motors | 1,161 | 14 | 0 |
| The streets and the Commerce Way corner | 560 | 0 | 0 |

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Collision & Recovery from Commerce Way | 6,219,665 | 874 | 18.5M | 1,018 |
| Collision & Recovery repair bays | 76,965 | 169 | 0 | 0 |
| Collision & Recovery yard | 924,193 | 315 | 14.1M | 1,215 |
| Travel Center store front | 300,759 | 166 | 9.88M | 747 |
| Travel Center store | 635,515 | 262 | 12.1M | 747 |
| Commercial Motors from the Loop | 204,191 | 153 | 4.49M | 645 |
| Commercial Motors truck shop | 30,972 | 30 | 0 | 0 |
| Town line from Maplewood | 6,718,001 | 742 | 21.3M | 795 |

The other 26 views read within the usual run-to-run spread of version 58's. Client memory 2,597 MB in
Studio (with the editor); 83,168 instances; 494 lights streamed in, 43 of them casting shadows (none
of them Motor Row's).

**The view from Commerce Way is the town behind the business, not the business.** With Collision &
Recovery hidden on the player's side, section by section, the view rises to 10.99 million
triangles: the building hides the town beyond it. What the business itself adds:

| Hidden | From Commerce Way | Over the yard |
|---|---|---|
| Its vehicles (8, from the vehicle library) | 43,000 triangles | 51,000 triangles; 440 of the view's draw calls, almost all in the shadow pass |
| Its planting (36 boxwood, 19 grass clumps) | 83,000 | 99,000 |
| Its building and inside | the view gets heavier (the town shows through) | the view gets heavier (the town shows through) |

- **The Travel Center's store front** reads 300,759, up from 274,110: Collision & Recovery's
  frontage planting is in that view's distance (hidden, it reads 252,823, 8% below version 59's,
  the lighter grass's saving).
- **Nothing was changed** to make these readings; the guide's rule holds.

**The town line from Maplewood, with Motor Row hidden in parts on the player's side** (two rounds,
each pair read seconds apart; this view's draw calls vary between runs, 616 to 742 with everything
in place, so the differences within a round are what count):

| Hidden | Triangles saved | Draw calls saved |
|---|---|---|
| Collision & Recovery's 8 vehicles | 0.03M to 0.04M | 66 to 68 |
| Collision & Recovery, all of it | 0.14M to 0.18M | 72 to 82 |
| The streets and the Commerce Way corner | none (−0.01M) | none |
| The Travel Center and Commercial Motors | 0.45M to 0.48M | 44 to 51 |
| All of Motor Row | 0.75M to 0.77M | 135 to 151 |

- **Collision & Recovery is 560 studs from that camera and costs it about 75 draw calls, nearly
  all its parked vehicles.** The vehicle library's passenger cars are 50 to 56 parts each, 40 to 46
  of them separate meshes (the sedan and SUV), and the tow trucks 64. Each separate mesh is drawn
  on its own at any distance. Commercial Motors' nine vehicles cost that view about 25.
- **The town line is above the 600 reference point again** with Collision & Recovery in place.
  Options, none taken (the user's decision): the vehicle library merges each car's meshes (the
  library's work, which fits with the paint-mask rebuild of the bodies); fewer parked vehicles at
  Collision & Recovery (three stand inside the building); or parked vehicles drawn only near the
  player. The first changes nothing on screen.
- **The user's decisions (2026-12-18):**
  - **Approved:** the vehicle library merges each vehicle's static body meshes during the paint-mask
    rebuild, keeping separate the wheels, glass, lights, the paintable surfaces, the collision
    geometry and anything future gameplay needs. Asked of Transportation & Logistics, who keep the
    library; Motor Row's parked vehicles pick up the merged bodies when they're in the library.
  - **Not now:** removing parked vehicles only to save draw calls.
  - **Approved:** the lighter boxwood everywhere (LANDSCAPING_STANDARD.md); the other repeated plants
    are on that file's backlog, not delaying Motor Row.

### Planting: what the boxwood and ornamental grass cost (2026-12-18, version 59)

Read by the Motor Row session for the landscaping study ([LANDSCAPING_STANDARD.md](LANDSCAPING_STANDARD.md)),
in its own playtest (stopped). Each plant type was hidden in turn on the player's side only, then
put back. The showroom's new masonry adds 4 parts (Commercial Motors 1,165); nothing else changed.

| View | Triangles | Grass | Boxwood | Draw calls (all in place → both hidden) | Shadow triangles | Planting's share of them |
|---|---|---|---|---|---|---|
| Commercial Motors from the Loop | 252,498 | 94,103 | 0 | 150 → 150 | 4.41M | 2.22M |
| Commercial Motors showroom corner (new reading) | 159,359 | 66,656 | 0 | 112 → 111 | 1.29M | 0.58M |
| Travel Center store front | 274,110 | 35,288 | 68,908 | 164 → 162 | 9.60M | 3.40M |
| Town line from Maplewood | 6.59M | 0.77M | 0.62M | 633 → 641 | 20.6M | 4.50M |
| Academy yard | 663,477 | 109,779 | 149,791 | 155 → 153 | 5.62M | 2.08M |

- **Draw calls don't move**: each plant is one shared mesh drawn in batches. The cost is triangles
  (a fifth to two fifths of each view) and the shadow pass.
- **Nothing was changed.** The lighter look-alikes, what they would save, and the standard for new
  sites are in LANDSCAPING_STANDARD.md. Any swap needs your approval first.

### Motor Row: the Travel Center and Commercial Motors (2026-12-18, version 58)

Read by the Motor Row session in a playtest right after the warehouse corrections' run, with nothing
changed in between. Four new views in `PerfViews.luau`: the Travel Center's store front (from the car
pumps) and inside its store, Commercial Motors from the Loop and inside its truck shop. The other 27
views read as in the run below, within the usual variation between runs (Star Laundry's entrance
278, the others within 4).

| Area | Parts | Lights | Casting shadows |
|---|---|---|---|
| The Travel Center | 1,678 | 15 | 0 |
| Commercial Motors | 1,161 | 14 | 0 |

| View | Triangles | Draw calls | Shadow draw calls |
|---|---|---|---|
| Travel Center store front | 274,134 | 164 | 576 |
| Travel Center store | 934,751 | 337 | 576 |
| Commercial Motors from the Loop | 252,450 | 150 | 478 |
| Commercial Motors truck shop | 38,254 | **31** | 292 |

**The town line from Maplewood, with each site hidden in turn on the player's side** (three readings
each, the camera moved away and back between them; they agreed within a draw call):

| | Triangles | Draw calls |
|---|---|---|
| Everything in place | 6.59M | 644 |
| The Travel Center hidden | 6.05M | 605 |
| Commercial Motors hidden | 6.50M | 619 |
| Both hidden | 5.93M | 566 |

- **Commercial Motors** costs that view about 0.09 million triangles and 25 draw calls; **the
  Travel Center** about 0.54 million and 39. Its planting (137 boxwood and 34 grass clumps along
  the kerb strip, realistic meshes of a few thousand triangles each) and its three parked rigs are
  the largest pieces. With both hidden the view is back where it was at version 49 (566; 571 then).
- The town line is about the 600 reference point with Motor Row in place. Every Motor Row view of
  its own is well under it. Nothing was changed: the guide's rule (no cuts to planting, trees,
  shadows or quality without your approval) holds.

### Warehouse corrections (2026-12-18, after version 58)

One playtest after the warehouse corrections (saved in versions 56 and 58) with Star Laundry's
forklift put back, and Motor Row's Travel Center and Commercial Motors in place (version 58). Read by the warehouse
corrections session; the counts are in [WAREHOUSE_CORRECTIONS.md](WAREHOUSE_CORRECTIONS.md).

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 41,297 | 10,902 | 478 | 43 (all in Maplewood) |
| Westbridge | 27,500 | 5,390 | 349 | **0** |
| Commerce Park | 18,093 | 2,475 | 240 | 0 |

**Rendering** (`PerfViews.luau`, 27 views; shadows apart):

| View | Triangles | Draw calls | Shadow draw calls | Last reading |
|---|---|---|---|---|
| Service Road, the docks | 981,666 | 225 | 457 | 228 (version 49) |
| Commerce Park from above | 2,590,232 | 639 | 497 | 602 (version 49) |
| Harvest warehouse | 150,846 | **109** | 352 | 140 (version 43) |
| Brightwater entrance | 354,114 | 261 | 580 | 282 (version 48) |
| Brightwater warehouse | 198,689 | **241** | 0 in this run | 277 (version 43) |
| Star Laundry entrance | 1,181,915 | 297 | 0 in this run | 307 (version 43) |
| Star Laundry wash floor | 65,805 | **162** | 562 | 191 (version 43) |
| Copper Spoon entrance | 1,014,011 | 375 | 696 | 359 (version 49) |
| Copper Spoon kitchen hall | 50,128 | 111 | 202 | 133 (version 43) |
| Copper Spoon tasting room | 478,022 | 176 | 525 | 197 (version 43) |
| Copper Spoon event studio | 201,022 | 97 | 512 | 135 (version 43) |
| Sawyer entrance | 163,322 | 182 | 537 | 185 (version 43) |
| Sawyer warehouse | 27,204 | **128** | 465 | 139 (version 43) |
| Sawyer timber shed | 92,395 | 141 | 556 | 129 (version 43) |
| Lakeside entrance | 3,116,465 | 418 | 683 | 421 (version 49) |
| Lakeside warehouse | 448,928 | **256** | 667 | 296 (version 45) |
| Lakeside showroom | 207,657 | 225 | 680 | 257 (version 45) |
| Lakeside planning studio | 427,375 | 281 | 605 | 236 (version 45) |
| Academy entrance | 55,528 | 66 | 0 in this run | 78 (version 45) |
| Academy warehouse | 33,110 | 73 | 326 | 77 (version 43) |
| Academy yard | 663,481 | 155 | 362 | 158 (version 49) |
| Junction entrance | 73,983 | 141 | 560 | 141 (version 49) |
| Junction warehouse | 25,636 | 136 | 634 | 132 (version 49) |
| Junction truck court | 1,232,664 | 244 | 672 | 234 (version 49) |
| Junction control room | 36,382 | 151 | 603 | 148 (version 49) |
| Town line from Maplewood | 6,618,728 | 644 | 668 | 571 (version 49) |
| Gateway Drive's west end | 689,802 | 63 | 367 | 64 (version 49) |

- **The warehouse views are all lower** than their last readings: Harvest −31, Brightwater −36,
  Star Laundry's wash floor −29, Sawyer −11, Lakeside −40. The wash floor's 65.8k triangles show
  the barrier's moved opening doesn't let the Service Road draw through (it once added 570k).
- **The town line** read 644, then 524 and 590 in a second playtest with nothing changed: it varies
  more than the other views. Its triangles rose 5.9 → 6.6 million since version 49. Hiding all of Motor Row
  in that playtest took off about 0.7 million triangles and about 50 draw calls. The Motor Row
  section above splits it by site: mostly the Travel Center (about 0.54 million and 39), and
  Commercial Motors about 0.09 million and 25. Hiding Commerce Park took off about 1.2 million and 120.
- **From above** read 639, then 611 and 639: about the 600 reference point, as before.
- **The planning studio** 281 (236 at version 45) is Lakeside's, untouched by the corrections; worth
  watching in the next run.
- **Memory** (Studio, comparison only): textures 249 MB (264 at version 49); 80,259 instances on
  the player's side (74,859 at version 49: Motor Row's two sites and the vehicle library since). 478
  lights streamed in, 43 casting shadows.
- **Log:** only Studio's usual data-store notices, the known asset-type notice from an avatar item
  and the "Removed invalid attribute" builder notes.

### Version 49 (2026-12-17): Westbridge corrections after the phone playtest (checkpoint)

Street-name signs, the finished road end at Gateway Drive, the town line joined to Maplewood, the
floating labels for Maple Creek and Commerce Park put away, Junction's correction pass, the grass
fix for the truck wells, and the academy's lit truck bay (its own session, saved together).

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 37,749 (+156 since version 48) | 10,257 (+42) | 449 (+6) | 43 (all in Maplewood) |
| Westbridge | 23,936 (+160) | 4,745 | 320 | **0** |
| Commerce Park | 17,761 (+40) | 2,427 | 240 | 0 |
| Junction | 2,328 (+8) | 301 | 16 | 0 |
| Academy | 2,509 | 354 | 41 (+6: the truck bay's 12 high bays replace 6 downlights) | 0 |
| **Westbridge streets** (new) | **120** | 42 | **0** | 0 |

- **The streets, by section:** Signs 42 parts (seven signposts, two blades each; 28 lettering
  panels); RoadEnd 57 (the sidewalk round the end, one signpost, a planted bed, an oak and two
  maples: the 42 meshes); TownLine 21 (the sidewalk taper, the road strip, the paint, and six
  invisible markers for the grass service). Every lettering panel is on the distance rule.
- **The four floating labels** (Maple Creek, Maple Creek Trail, Commerce Park, Commerce Park
  Service Road) are set aside in ServerStorage, not deleted: −4 parts in the map.
- **No new images or generated meshes:** the trees and planting are the store's, the signs plain
  parts with lettering.

**Rendering** (one playtest, `PerfViews.luau`, 27 views; shadows apart):

| View | Triangles | Draw calls | Shadow draw calls | At version 48 |
|---|---|---|---|---|
| Service Road, the docks | 982,785 | 228 | 491 | 284 |
| Commerce Park from above | 2,585,814 | 602 | 438 | 670 |
| Copper Spoon entrance | 1,005,972 | 359 | 567 | 396 |
| Lakeside entrance | 3,115,449 | 421 | 678 | 454 |
| Junction entrance | 73,983 | 141 | 483 | 146 |
| Junction warehouse | 25,566 | 132 | 560 | 133 |
| Junction truck court | 1,280,784 | 234 | 600 | 264 |
| Junction control room | 36,312 | 148 | 528 | 151 |
| Academy yard | 664,942 | 158 | 0 | — |
| **Town line from Maplewood** | 5,875,934 | 571 | 751 | new |
| **Gateway Drive's west end** | 689,815 | 64 | 367 | new |

- **Nothing went up.** Every view is level with version 48 or lower, within Studio's difference
  between runs (about ±20 draw calls; some lower readings, such as from above, are that
  variation, not a saving).
- **The town line** is the first fixed view from Maplewood: 571 draw calls, under the 600 reference
  point. Its 5.9 million triangles are Maplewood's tree line and front-yard trees with Westbridge's
  boulevard trees behind; the new street pieces there are a few flat parts. It's the baseline for
  later readings, not a change.
- **The road end** is a light view: 64 draw calls.
- **Memory** (Studio, comparison only): textures 264 MB (268 at version 48); 74,859 instances on
  the player's side.
- **Grass:** in play there is no terrain anywhere in Westbridge (the truck wells, lake and creek
  are clear). At the town line, Maplewood's lawn now runs level to the line instead of dipping
  into a trench; the extra row of ground is under Westbridge's ground, out of sight.
- **Log:** only Studio's usual data-store notices, the known asset-type notice from an avatar item
  and the "Removed invalid attribute" builder notes. The bicycle diagnostic is running
  ("[BikeTurn] watching for sudden bicycle turns").

**On your phone:** the town line, the signs, the road end and the docks are on the testing
checklist (Q-W).

### Version 48 (2026-12-17): Junction Freight & Parcel built (for review)

**The budget, set before construction:** 2,000–2,500 parts (the concept said about 2,000; the
operational requirements added the dock equipment, the destination lanes, the exception area and
the staff rooms), at most 16 lights and none casting a shadow, no new textures or generated meshes
(the trucks are the academy's, the van the game's, the trees the store's), repeated models for
racks, cages, parcels and vehicles, and every sign's lettering on the distance rule.

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 37,593 (+2,313 since version 46) | 10,215 | 443 | 43 (all in Maplewood) |
| Westbridge | 23,776 (+2,314) | 4,703 | 314 | **0** |
| Commerce Park | 17,721 (+2,311) | 2,427 | 234 | 0 |
| **Junction** | **2,320** | 301 | **16** | **0** |

- **Junction by section:** Site 505 (250 of the meshes: the hedge, trees and planting; 1 light,
  the courier canopy); Shell 351
  (1 light, the entrance canopy); Docks 202 (2: the dock canopy and the drivers' room); Warehouse
  383 (6 high bays); Sort 368 (none: the high bays light it); Office 334 (6: two panels downstairs,
  the stair pendant, three panels upstairs); Fleet 177 (the rig, box truck, van and two cargo
  bikes). Within the budget.
- **Images:** no new images. 119 surface appearances use 4 existing image ids (the store trees);
  65 lettering panels, all on the distance rule.

**Rendering** (one playtest, `PerfViews.luau` with the four Junction views; shadows apart):

| View | Triangles | Draw calls | Shadow draw calls | At version 46 |
|---|---|---|---|---|
| Service Road, the docks | 1,013,603 | 284 | 661 | 278 |
| Commerce Park from above | 2,418,363 | 670 | 615 | 613 |
| Brightwater entrance | 368,436 | 282 | 0 | 279 |
| Copper Spoon entrance | 1,022,428 | 396 | 411 | 347 |
| Lakeside entrance | 3,132,743 | 454 | 875 | 462 |
| **Junction entrance** | 77,439 | 146 | 563 | new |
| **Junction warehouse** | 29,040 | 133 | 684 | new |
| **Junction truck court** | 1,297,118 | 264 | 801 | new |
| **Junction control room** | 39,816 | 151 | 659 | new |

- **Junction's own views** are 133–264 draw calls, well under the 600 reference point. The truck
  court's 1.3 million triangles are the long view west across the court (Sawyer, the trees and the
  Commons beyond), as at the Lakeside entrance.
- **Junction's share of the other views**, measured by hiding it in the playtest (the same method
  as Lakeside): from above **+27** draw calls (Lakeside added about 57, the academy about 93); the
  Copper Spoon entrance **+43**, 37 of them its lettering: the logo, name and DOCKS 1–4 on the dock
  face look west toward the Copper Spoon and keep no limit under the distance rule, like the
  academy's big lettering. Every other view moved by no more than Studio's difference between two
  runs (about ±20: the Lakeside entrance read 454 and 407 in two runs with nothing changed).
  "From above" at 670 is over the 600 reference point (context, not pass or fail); Junction's part
  of it is small.
- **Triangles from above** rose 1.77 → 2.42 million; hiding Junction brings the view to 1.80, so
  about 0.6 million are Junction's, almost all its store trees and hedge seen from the air.
- **Memory** (Studio, comparison only): textures 268 MB (264 at version 46: the same images,
  Studio's variation between runs); 74,563 instances on the player's side.
- **Lighting:** 16 lights, none casting a shadow. Every office, corridor, stair and workstation is
  in range of at least two lights (the high bays light the sort floor and reach the office through
  its glazing); the lowest readings are the drivers' check-in and the ground-floor WC, both lit as
  seen in the screenshots.
- **Log:** only Studio's usual data-store notices, the known asset-type notice from an avatar item,
  and the "Removed invalid attribute" builder notes (technical cleanup list). Nothing from
  Junction.

**On your phone:** outstanding until tested on a physical device (testing checklist Q1).

### Phone playtest, 2026-12-17 (your readings, on the bicycle)

Read on a physical phone from the Developer Console while riding round Westbridge (Town Hall and
Commerce Park). Published Grind Line Test, with version 42's lettering distances.

| Where | Memory | CPU (a frame) | GPU (a frame) | Ping |
|---|---:|---:|---:|---:|
| The Copper Spoon | 1,210.81 MB | 17.01 ms | 13.24 ms | 34 ms |
| Brightwater Linen | 1,179.20 MB | 17.26 ms | 13.26 ms | 33 ms |
| WB Produce | 1,176.39 MB | 17.14 ms | 13.90 ms | 34 ms |
| Star Laundry | 1,172.55 MB | 16.43 ms | 15.48 ms | 33 ms |
| WB Produce's storefront | 1,169.46 MB | 15.42 ms | 13.29 ms | 33 ms |

- **Frame rate:** the slower of CPU and GPU sets it. The CPU's 15.4–17.3 ms is about 58–60 FPS,
  close to the phone's 60 cap.
- **Memory:** falling as you rode (1,211 → 1,169 MB). Streaming is releasing what you leave behind,
  so nothing is building up.
- **GPU:** highest at Star Laundry (15.5 ms), still under the CPU's time. It's the first place to
  look if a later building pushes the GPU past the CPU.
- **Network:** low traffic and 33–34 ms ping.
- **Found on the ride:** the bicycle's sudden hard left turn (testing checklist, Q-B2), being
  investigated separately.

### Version 46 (2026-12-17): Lakeside approved (checkpoint)

Lakeside's final corrections only: the maple at 70%, the black tablecloth and the event library's
linen options (ServerStorage, not loaded by players), and the stair builder's upright top ends.

| Area | Parts | Lights | Casting shadows |
|---|---|---|---|
| The whole map | 35,280 (+12) | 427 | 43 (all in Maplewood) |
| Westbridge | 21,462 (+12) | 298 | **0** |
| Commerce Park | 15,410 (+12) | 218 | 0 |
| Lakeside | 1,964 (+12, the stair's upright ends) | 14 | 0 |

| View | Triangles | Draw calls | Shadow draw calls | At version 45 |
|---|---|---|---|---|
| Service Road, the docks | 1,009,282 | 278 | 717 | 278 |
| Commerce Park from above | 1,773,745 | 613 | 638 | 622 |
| Brightwater entrance | 365,348 | 279 | 726 | 279 |
| Copper Spoon entrance | 719,280 | 347 | 833 | 345 |
| **Lakeside entrance** | 3,150,719 | 462 | 888 | 459 |
| **Lakeside warehouse** | 476,500 | 297 | 792 | 296 |
| **Lakeside showroom** | 237,734 | 258 | 847 | 257 |
| **Lakeside planning studio** | 145,936 | 237 | 639 | 236 |

- **Texture memory, 200 MB at version 43 → 258 at version 45 → 264 now** (Studio, comparison
  only). Measured in steps: 200 → 244 with Lakeside's finishing pass alone, so that pass is the
  cause: about 22 MB for its four new generated pieces (banquet chair, arch, flower wall,
  centrepiece), about 10 MB for its five photographs (768 × 512), the rest its fabric swatches
  and other new pieces. The academy's completion (244 → 258) added no images a player loads, and
  this run read 264 with the same images as version 45: Studio's reading moves by several MB
  between runs. Recorded only (no optimisation pass now). If the phone shows memory pressure, the
  photographs can be halved in size with no visible change at their viewing distance.
- **Log:** only Studio's usual data-store notices, the known asset-type notice, and the "Removed
  invalid attribute" lines (text attributes over 50 characters, builder notes only: upgrade
  backlog, technical cleanup).

**On your phone:** outstanding until tested on a physical device.

### Version 45 (2026-12-17): Lakeside's finishing pass and final corrections (one save with the academy)

One save for both sessions: Lakeside's finishing pass and your final corrections (the stair rebuilt
with the shared stair builder, softer light in the wedding display and the planning studio, the
warehouse staging and forklift moved), and the academy's corrections and completion (its own
counts in TRANSPORT_ACADEMY_PLAN.md).

**Geometry** (version 43 → 45):

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 35,268 (+511) | 9,914 (+52) | 427 (+14, all in the academy) | 43 (all in Maplewood) |
| Westbridge | 21,450 (+512) | 4,402 (+52) | 298 | **0** |
| Commerce Park | 15,398 (+512) | 2,126 (+52) | 218 | 0 |
| Lakeside | 1,952 (+299): 876 outside, 1,076 inside | 316 (+27) | 14 | 0 |

- **Lakeside by section:** Site 233; Shell 506; Docks 137 (+80: the van and both liveries);
  Showroom 475 (+176: moulding, photographs, counter panels, the restroom doors, the fabric
  samples, and 48 for the new stair, its railings and the stair cupboard); Studio 208 (+43: the
  portfolio console, fan decks, the upstairs restroom door); Warehouse 393 (the staged kit moved,
  none added).
- **Within the approved budget** of about 2,000 parts and at most 16 lights; no lights were added
  (the chandelier, the planning studio's pendant and its room glow were turned down).
- **Images:** 55 on the building (+12: five photographs, four fabrics, the new generated pieces'
  textures; the corrections added none). **Lettering:** 71 panels (+19: the photograph captions,
  the fabric and colour names, the liveries), each with its draw distance from `SignDistance`.

**Rendering** (one playtest after the corrections, `PerfViews.luau` with the planning studio view;
shadows apart):

| View | Triangles | Draw calls | Shadow draw calls | Draw calls at version 43 |
|---|---|---|---|---|
| Service Road, the docks | 1,009,276 | 278 | 715 | 282 |
| Commerce Park from above | 1,812,194 | 622 | 709 | about 605 |
| Brightwater entrance | 365,332 | 279 | 733 | 292 |
| Copper Spoon entrance | 718,354 | 345 | 833 | 340 |
| **Lakeside entrance** | 3,149,363 | 459 | 885 | 437 |
| **Lakeside warehouse** | 476,499 | 296 | 789 | 288 |
| **Lakeside showroom** | 237,692 | 257 | 844 | 249 |
| **Lakeside planning studio** | 145,935 | 236 | 638 | new |
| Academy entrance | 62,778 | 78 | 0 | (see the academy's plan) |
| Academy yard | 687,338 | 192 | 470 | (see the academy's plan) |

- **Lakeside's views** are 236–459 draw calls, under the 600 reference point, and within 8–22 of
  version 43 (the photographs, moulding, fabric samples and livery). The stair and the lighting
  changes didn't raise them (the showroom 268 and the warehouse 312 after the finishing pass).
- **From above 622**, about the 600 reference point (605 at version 43, 616 after the finishing
  pass alone; one playtest's reading).
- **Memory** (Studio, comparison only): total 2,178 MB (it includes the editor); textures 258 MB
  (200 at version 43). About 22 MB is Lakeside's four new generated pieces (banquet chair, arch,
  flower wall, centrepiece) and about 10 MB its five photographs (768 × 512); the corrections
  added none. If the phone shows memory pressure, the
  photographs can be halved in size with no visible change at their viewing distance.
- **Instances** on the player's side 71,251; 427 lights streamed in, 43 casting shadows.
- **Frame rate** can't be read in Studio here (the playtest window runs in the background).

**On your phone:** outstanding until tested on a physical device.

### Version 43 (2026-12-17): Lakeside Event Rentals built (for review)

**Studio isn't a phone.** These figures compare one checkpoint with the next. Version 43 also holds
the Transportation & Logistics Academy, built at the same time in its own session (its own counts
are in TRANSPORT_ACADEMY_PLAN.md, section 12).

**Geometry** (version 42 → 43, both buildings):

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 34,757 (+3,895) | 9,862 (+618) | 413 (+35) | 43 (all in Maplewood) |
| Westbridge | 20,938 (+3,897) | 4,350 (+618) | 284 (+35) | **0** |
| Commerce Park | 14,886 (+3,894) | 2,074 (+618) | 204 (+35) | 0 |
| Lakeside | 1,653: 796 outside, 857 inside | 289 | 14 | 0 |

- **Lakeside by section:** Site 233; Shell 506; Docks 57; Showroom 299; Studio 165; Warehouse 393.
  The site's greybox marker and apron piece were set aside, so the totals rose by a few less.
- **The approved budget** was about 2,000 parts and at most 16 lights.
- **Images:** 43 on the building, 12 new to the world (the generated event equipment's textures).
- **Lighting:** 14 plain lights (1 under the canopy, 1 at the docks, 4 in the showroom, 4 upstairs,
  4 high-bays in the warehouse), none casting a shadow.
- **Lettering:** 52 lettering panels, with draw distances from `SignDistance` like every building.

**Rendering** (one playtest, version 43, `PerfViews.luau` with the three Lakeside and three academy
views; without shadows, then the shadow pass; lettering is the UI pass):

| View | Triangles | Draw calls (lettering) | Shadow triangles | Shadow draw calls | Draw calls at version 42 (lettering) |
|---|---|---|---|---|---|
| Service Road, the docks | 1,010,186 | 282 (104) | 14.7M | 618 | 266 (98) |
| Commerce Park from above | 1,745,742 | **614 (185)** | 10.9M | 616 | 466 (129) |
| Harvest warehouse | 160,354 | 140 (62) | 3.9M | 428 | 64 (13) |
| Brightwater entrance | 365,480 | 292 (182) | 11.4M | 730 | 225 (125) |
| Brightwater warehouse | 211,904 | 277 (168) | 9.0M | 615 | 210 (113) |
| Star Laundry entrance | 1,195,826 | 307 (161) | 0 in this run | — | 279 (133) |
| Star Laundry wash floor | 73,503 | 191 (131) | 9.2M | 672 | 146 (86) |
| Copper Spoon entrance | 717,612 | 340 (183) | 14.8M | 817 | 325 (172) |
| Copper Spoon kitchen hall | 54,844 | 133 (75) | 4.8M | 598 | 83 (26) |
| Copper Spoon tasting room | 479,068 | 197 (55) | 2.0M | 206 | 128 (20) |
| Copper Spoon event studio | 185,574 | 135 (33) | 8.3M | 642 | 73 (15) |
| Sawyer entrance | 174,736 | 185 (90) | 2.5M | 478 | 179 (89) |
| Sawyer warehouse | 41,882 | 139 (73) | 2.1M | 408 | 129 (63) |
| Sawyer timber shed | 96,958 | 129 (55) | 0 in this run | — | 54 (16) |
| **Lakeside entrance** | 3,093,919 | 437 (141) | 16.6M | 836 | new |
| **Lakeside warehouse** | 432,215 | 288 (157) | 11.8M | 758 | new |
| **Lakeside showroom** | 184,778 | 249 (147) | 13.4M | 795 | new |
| Academy entrance | 58,606 | 72 (28) | 0 in this run | — | new |
| Academy warehouse | 37,508 | 77 (21) | 0 in this run | — | new |
| Academy yard | 621,220 | 204 (54) | 5.2M | 470 | new |

- **Lakeside's own views** are 249–437 draw calls, under the 600 reference point.
- **The Lakeside entrance's 3.1 million triangles aren't Lakeside's.** It's the long view past the
  building down Commerce Way. Hiding parts of the world one at a time in the playtest: the entrance
  and bridge area carry about 0.60 million, the Commons 0.53 million, Maplewood 0.39 million, the
  street trees 0.21 million and the park 0.19 million. Hiding Lakeside itself *raises* the view to
  9.2 million, because the building screens what's behind it.
- **From above, about 605 draw calls** (614, 607 and 603 across three readings; 466 at version 42),
  just over the 600 reference point. Hiding each building in turn: Lakeside adds about 57 (14 of
  them its lettering; its warehouse, seen through the roof lights, and its showroom 13 each, the
  site 6), the academy about 93. No single part of Lakeside stands out.
- **Lettering in far views rose, all of it the academy's.** Views of other buildings gained 10–57
  lettering draw calls although those buildings haven't changed (the Harvest warehouse 13 → 62,
  the Copper Spoon kitchen hall 26 → 75, the Sawyer timber shed 16 → 55). Turning the academy's
  lettering off in the playtest brings each back exactly to its version 42 number; Lakeside's
  lettering adds none there (14 at Brightwater's entrance, its neighbour, as the distance rule
  intends). All 68 of the academy's panels have exactly the distance the rule gives (the academy
  session rechecked each). 21 have no limit, by the rule: its 16 painted ground words have letters
  3 to 14 studs tall and its 5 liveries draw their own solid backing, so each would reach past
  1,000 studs, and the rule leaves those unlimited. Its others reach 200 to 2,800 studs (the
  warehouse floor words 1,450 to 2,800), more than the 150 to 450 studs to those views. So the rule
  works as designed; big lettering simply reaches far. Lakeside's 52 follow the same rule (only the
  van bay's VANS has no limit). The academy session is putting the options to cut this cost, with
  no visible change, to you.
- **Shadows:** four views read no shadow pass in this run (as happened at version 40); the shadow
  figures are listed apart as always and the approved shadows stay.

**Memory** (the same playtest; Studio's totals include the editor, so for comparison only):
textures 200 MB (196 at version 42), interface 42 MB (38.5), parts 37 MB, meshes 42 MB. 70,312
instances on the client; 413 lights streamed in, 43 casting shadows (all in Maplewood).

**On your phone:** outstanding until tested on a physical device.

### Version 42 (2026-12-17): lettering draw distances (checkpoint)

**What changed:** every lettering panel in Westbridge (309 `SurfaceGui`s) now stops drawing at the
distance where its lettering is about **2 pixels tall** on a 1080-line screen (smaller still on a
phone): too small to read, so it goes without a visible pop (approved 2026-12-16). Nothing else in
the place changed. `tools/westbridge-build/SignDistance.luau` sets it; every builder applies it to
the section it builds, so rebuilt and new buildings get it too.
(Corrected 2026-12-17, version 45: for lettering on a part's top or bottom face, such as floor and
ground words, it read the lettering's height from the wrong side of the part. Every section built
since has it: the academy and Lakeside's rebuilt sections. Four panels at The Copper Spoon (its
service yard) and six at Sawyer (its warehouse and yard) keep the old reading until they're rebuilt
or the rule is run on them; TRANSPORT_ACADEMY_PLAN.md section 12.)

| Lettering | Panels | Stops drawing at |
|---|---|---|
| **No limit** | 52 | The business names, the Westbridge monument, the dock and truck-route boards, the van stalls, the STOP sign |
| **Outside** | 140 | 480 × the line height, at least 200 studs: e.g. accessible parking 320–350, the bridge's MAPLE CREEK 700, the Commerce Park pylon 840, the truck route board 870 |
| **Inside** | 117 | 400 × the line height, at least 60 studs: product and bin labels from 60, aisle signs about 480–620, the big boards up to 1,530 |

**Rendering** (one playtest, the fixed views, shadows apart as always; run in the order new rule,
no limits, new rule again, to check the session didn't drift):

| View | Draw calls, no limits (lettering) | Draw calls, new rule (lettering) |
|---|---|---|
| Service Road, the docks | 266 (98) | 266 (98) |
| Commerce Park from above | 502 (163) | **466 (129)** |
| Harvest warehouse | 64 (13) | 64 (13) |
| Brightwater entrance | 249 (149) | **225 (125)** |
| Brightwater warehouse | 227 (129) | **210 (113)** |
| Star Laundry entrance | 315 (170) | **279 (133)** |
| Star Laundry wash floor | 161 (101) | **146 (86)** |
| Copper Spoon entrance | 337 (183) | **325 (172)** |
| Copper Spoon kitchen hall | 83 (26) | 83 (26) |
| Copper Spoon tasting room | 128 (20) | 128 (20) |
| Copper Spoon event studio | 73 (15) | 73 (15) |
| Sawyer entrance | 179 (89) | 179 (89) |
| Sawyer warehouse | 129 (63) | 129 (63) |
| Sawyer timber shed | 54 (16) | 54 (16) |
| **All 14 views** | **2,767 (1,235)** | **2,627 (1,098)** |

- **140 fewer draw calls across the views (5%), 137 of them lettering (11%).** The views that look
  across Commerce Park gain most; views inside one building, with its own labels close by, don't
  change. The first new-rule run, made while the world was still loading, read 2,606; the repeat is
  shown. Triangles are unchanged (lettering adds almost none).
- **Frame time:** the time Roblox spends preparing each frame for drawing (MicroProfiler,
  `RenderView` and `updateRenderQueue`, 15 frames at each view) averaged 2.14 ms with no limits and
  2.12 ms with the new rule: no measurable difference on this PC. Whole-frame times can't be
  compared here: Studio's window was in the background, which holds it at about 10 frames a second
  whatever is drawn. Draw calls are work for the graphics chip and its driver, which is what phones
  are short of, so the phone test is where it shows.
- **Memory:** unchanged. Interface 38.6 → 38.5 MB, textures 197 → 196 MB, parts 34 MB. The lettering
  stays loaded; only its drawing stops.
- **Processing:** setting all 309 takes 0.07 seconds, once, when a section is built. `MaxDistance`
  is an engine property: no script runs in play.
- **Popping:** by its own size rule, a line stops at about 1.6 pixels outside and 1.9 inside (its
  capitals about 1.1 and 1.3). From 348 random camera spots across Westbridge, standing and from the
  air, every sign stopped by this rule that was still in plain sight was under 2 pixels tall.
- **Two shortcuts tried and dropped:**
  - Stopping every indoor sign at 250 studs saved more (2,766 → 2,516), but 77 indoor signs (the
    Copper Spoon's tasting and events boards, Sawyer's inbound and outbound boards, aisle signs)
    were still 3 to 12 pixels tall there, so they could blink off through a window.
  - Tracing lines of sight out of each room to stop closed-in signs early missed narrow doorways
    (Harvest's freezer sign showed 4.5 pixels tall through the cold dock's strip curtain), and the
    thorough version took about four minutes per rebuild.
- **Each new building** gets the same rule, so the saving grows as Commerce Park fills: from far
  away, its small labels are never drawn.
- **Screenshots:** none this time; Studio's viewport wasn't on screen.

**On your phone:** row Q3 in the master testing checklist (lettering appears and disappears without
a visible pop, names and street signs always there).

### Version 40 (2026-12-16): Sawyer Lumber & Building Supply approved (checkpoint)

**Studio isn't a phone.** These figures compare one checkpoint with the next. The phone test on a
physical device is still outstanding. Version 39 is the first save with Sawyer; version 40 is the
same build, saved again after the clearance check.

**Geometry** (version 38 → 40):

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 30,862 (+1,852) | 9,244 (+130) | 378 (+15) | 43 (all in Maplewood) |
| Westbridge | 17,041 (+1,856) | 3,732 (+130) | 249 (+15) | **0** |
| Commerce Park | 10,992 (+1,855) | 1,456 (+130) | 169 (+15) | 0 |
| Sawyer | 1,865: 1,304 outside, 561 inside | 130 | 15 | 0 |

- **Sawyer by section:**
  - Site 273;
  - Yard 632 (the timber shed, its racks and stock, the outdoor yard, a pickup and trailer);
  - Shell 324;
  - Docks 75;
  - Showroom 347;
  - Warehouse 214.
- **The concept's budget** was about 2,000 parts and at most 16 lights.
- **Images:** 44 on the building, 31 new to the world: 12 drawn packaging, label and texture images
  (the `GL_SW…` and `GL_Trade…` materials and two decals) and the generated props' textures.

**Rendering** (fresh Studio session, version 40; without shadows, then the shadow pass):

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Service Road, the docks | 1,005,701 | 269 | 13.3M | 480 |
| Commerce Park from above | 939,392 | 477 | 9.0M | 519 |
| Harvest warehouse | 133,426 | 65 | 3.5M | 480 |
| Brightwater entrance | 328,310 | 249 | 9.4M | 583 |
| Brightwater warehouse | 194,557 | 226 | 7.2M | 532 |
| Star Laundry entrance | 1,191,319 | 295 | 10.7M | 593 |
| Star Laundry wash floor | 72,165 | 161 | 7.5M | 542 |
| Copper Spoon entrance | 717,628 | 336 | 12.6M | 644 |
| Copper Spoon kitchen hall | 44,152 | 82 | 3.8M | 512 |
| Copper Spoon tasting room | 329,851 | 127 | 2.9M | 461 |
| Copper Spoon event studio | 98,764 | 73 | 7.3M | 545 |
| **Sawyer entrance** | 102,068 | 178 | 1.8M | 413 |
| **Sawyer warehouse** | 40,828 | 129 | 1.1M | 320 |
| **Sawyer timber shed** | 24,264 | 53 | 1.8M | 362 |
| Sawyer showroom inside (extra view, −504, 7, −814 → −500, 4, −840) | 58,396 | 155 | 1.1M | 313 |
| Sawyer landscaping bays (extra view, −460, 7.5, −862 → −460, 1.2, −876) | 14,958 | 66 | 0 in this run | — |

- **Sawyer is light to draw:** its views are 25,000–102,000 triangles and 53–178 draw calls. The
  big timber shed and yard cost little, because the stock is a few repeated pieces.
- **From above, 477 draw calls** (413 at version 38), now with Sawyer in the view; still under the
  600 reference point.
- **Signs and lettering are drawn everywhere.** Several views of other buildings rose by 10–47
  draw calls although those buildings haven't changed (Brightwater's entrance 208 → 249, its
  warehouse 186 → 226, Star Laundry's wash floor 147 → 161, the Copper Spoon's tasting room 107 →
  127). Hiding Sawyer's 71 lettering panels in a test session brought them back (202, 179, 141,
  117), all of it in the UI pass. Roblox draws every lettered sign and label (each `SurfaceGui`)
  wherever the camera is, not only when it's in view, and every building's lettering does the
  same; with Sawyer gone entirely the numbers matched the panels-hidden run.
  - **Possible fix, for your decision:** a draw distance on small lettering (product labels,
    station labels, notices), so it's drawn only when a player is near enough to read it. Big
    signs would keep a long distance. It would cut the UI pass in every view district-wide, but it
    changes what shows at a distance, so it needs your approval. **Approved 2026-12-16 and done in
    version 42** (above).
- **Triangles:** the Copper Spoon entrance (687,000 → 718,000) and tasting room (287,000 →
  330,000) read higher than at version 38 in this run, though those rooms haven't changed. The
  entrance has read between 615,000 and 718,000 across checkpoints with little change in between;
  the tasting room's rise isn't explained yet and is rechecked at the next checkpoint. Triangles
  cost far less than draw calls, and every view except the two that already were (the docks and
  Star Laundry's entrance) stays under 800,000.

**Texture memory** (fresh Studio session, read at load and after two minutes):

| Run | At load | After two minutes |
|---|---|---|
| Version 38 (The Copper Spoon approved) | 145 MB | 161 MB |
| **Version 40 (Sawyer approved)** | 143 MB | 177 MB |

- **Sawyer's 31 new images** account for the rise after two minutes, once the camera has visited
  Sawyer and loaded them; at load (before any view) it's unchanged.

**Lighting:** 15 plain lights in Sawyer (3 in the yard, 2 at the docks, 5 in the showroom, 3 in the
warehouse, 1 on the site, 1 on the shell), none casting a shadow.

**On your phone:** outstanding until tested on a physical device.

### Version 38 (2026-12-16): The Copper Spoon approved (checkpoint)

**Studio isn't a phone.** These figures compare one checkpoint with the next. The phone test on a
physical device is still outstanding.

**Geometry** (version 37 → 38):

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 29,010 (−104) | 9,114 (+65) | 363 | 43 (all in Maplewood) |
| Westbridge | 15,185 (−104) | 3,602 (+65) | 234 | **0** |
| Commerce Park | 9,137 (−104) | 1,326 (+65) | 154 | 0 |
| The Copper Spoon | 2,435 (−104): 1,361 outside, 1,074 inside | 649 (+65) | 17 | 0 |

- **The approved place setting at all 14 places.** The 14 settings are 150 parts, 80 of them
  meshes (the five tableware models each and the ten plated dishes). The settings built from shapes
  were 262 parts at version 36, so the building is 104 parts lighter than at version 37.
- **The tableware is shared:** each model is stored once (`GrindLineAssets.Tableware`) and every
  copy uses the same mesh.
- **Images:** 47 on the building (41 at version 36): the fork, knife, spoon, fridge, microwave and
  conference chair. The glasses carry none.

**Rendering** (fresh Studio session, version 38; without shadows, then the shadow pass):

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Service Road, the docks | 998,971 | 266 | 9.5M | 293 |
| Commerce Park from above | 729,515 | 413 | 8.7M | 480 |
| Harvest warehouse | 133,425 | 64 | 3.1M | 423 |
| Brightwater entrance | 327,210 | 208 | 9.1M | 603 |
| Brightwater warehouse | 193,430 | 186 | 0 in this run | — |
| Star Laundry entrance | 1,194,195 | 274 | 10.5M | 692 |
| Star Laundry wash floor | 71,699 | 147 | 7.2M | 564 |
| **Copper Spoon entrance** | 687,363 | 312 | 0 in this run | — |
| **Copper Spoon kitchen hall** | 35,494 | 78 | 3.1M | 442 |
| **Copper Spoon tasting room** | 286,652 | 107 | 1.1M | 129 |
| **Copper Spoon event studio** | 98,764 | 73 | 6.4M | 374 |

- **Draw calls held or fell** where the new tableware is: the tasting room 113 → 107, the entrance
  320 → 312, the event studio 72 → 73. The renderer groups the identical tableware meshes.
- **Triangles rose** in those views: the tasting room 238,000 → 287,000, the event studio
  78,000 → 99,000, the entrance 644,000 → 687,000. The generated glasses and cutlery are more
  detailed than the shapes they replace. Triangles cost far less than draw calls, and every view
  stays under the 800,000 reference point except the two that already were (the docks and Star
  Laundry's entrance, unchanged).
- **The other buildings' views are unchanged** (within a few draw calls, as between any two runs).
- **"0 in this run"** means the shadow pass hadn't drawn in that view's 1.5 seconds, as in earlier
  runs; it isn't a change.

**Texture memory** (fresh Studio session, read at load and after two minutes):

| Run | At load | After two minutes |
|---|---|---|
| Version 34 (refinements) | 128 MB | 147 MB |
| Version 35 | 134 MB | 161 MB |
| **Version 38 (approved)** | 145 MB | 161 MB |

- **The six new images** are about 8 MB. After two minutes the reading equals version 35's, within
  Studio's usual drift between sessions.

**Lighting:** unchanged, 17 lights in the building, none casting a shadow.

**Kept until the district-wide performance pass:** the dogwoods and the landscaping (below).

**On your phone:** outstanding until tested on a physical device.

### Version 37 (2026-12-16): The Copper Spoon final corrections

**Geometry** (before → after):

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 29,114 (+140) | 9,049 (+7) | 363 | 43 (all in Maplewood) |
| Westbridge | 15,289 (+140) | 3,537 (+7) | 234 | **0** |
| Commerce Park | 9,241 (+140) | 1,261 (+7) | 154 | 0 |
| The Copper Spoon | 2,539 (+140): 1,361 outside, 1,178 inside | 584 (+7) | 17 | 0 |

- **Where the 140 parts went:**
  - the lockers' doors, handles, vents and number plates (72);
  - the nine plate stands (36);
  - the rest: the meeting table's portfolios, menu samples, card and framed screen, the break
    table and bench frames, and the kitchenette.
- **The trial place setting** is the five tableware models plus the charger, plate, dish and
  napkin: about 10 fewer parts than the old setting.
- **7 more meshes:** the five tableware models, the fridge and the microwave. The conference chairs
  replace the gold chairs one for one.
- **Reused, not repeated:** the five tableware models are stored once in GrindLineAssets. Every
  copy uses the same mesh, which the renderer groups, so copying them to all 14 places adds meshes
  but few draw calls. The glasses carry no image.
- **New images:** 6, about 1.3 MB each compressed, about 8 MB together.
- **Rendering and memory** are measured at the checkpoint. That is after the trial setting is
  approved and copied to all 14 places (the tasting table's 10 and the sample table's 4), so the
  figures match what you approve.
- **On a phone:** still outstanding. It needs testing on a physical device.

### Versions 34–36 (2026-12-16): The Copper Spoon refinements

**Studio isn't a phone.** These figures come from a Studio playtest on this computer. They
compare one checkpoint with the next, but they don't confirm the game runs well on a phone. Only
the phone check (the Developer Console's Memory tab on your phone) does that, and it's still due.

**Geometry** (version 36; the refinements, before → after):

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 28,974 (+247) | 9,042 (+15) | 363 (+1) | 43 (all in Maplewood) |
| Westbridge | 15,149 (+247) | 3,530 | 234 (+1) | **0** |
| Commerce Park | 9,101 (+247) | 1,254 | 154 (+1) | 0 |
| The Copper Spoon | 2,399 (+247): 1,361 outside, 1,038 inside | 577 (+15) | 17 (+1, the light over the cakes) | 0 |

- **Where the 247 parts went:** mostly the 14 place settings, now 262 parts (about 19 each:
  charger, plate, the cutlery in two or three pieces each, a folded napkin, two glasses in three
  pieces each). Then the dessert table with its stands (19), the moulded wall (16), the balloon
  bunch (13), the cake boxes (5), the meeting table (5) and the van's livery.
- **15 more meshes,** mostly the ten plated dishes round the tasting table; the other new
  generated props are the armchair, the plain sponge, the plain cupcakes and the small cake.
- **The flower wall and the 12-balloon garland are gone.**

**Rendering** (fresh Studio session, version 35; without shadows, then the shadow pass):

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Service Road, the docks | 1,003,177 | 271 | 13.4M | 628 |
| Commerce Park from above | 733,306 | 413 | 8.7M | 544 |
| Harvest warehouse | 133,425 | 64 | 3.1M | 419 |
| Brightwater entrance | 327,202 | 207 | 9.1M | 601 |
| Brightwater warehouse | 193,430 | 187 | 6.9M | 483 |
| Star Laundry entrance | 1,194,175 | 274 | 10.5M | 688 |
| Star Laundry wash floor | 71,699 | 147 | 0 in this run | — |
| **Copper Spoon entrance** | 644,241 | 320 | 12.0M | 622 |
| **Copper Spoon kitchen hall** | 35,422 | 78 | 1.5M | 141 |
| **Copper Spoon tasting room** (new view) | 238,051 | 113 | 2.2M | 363 |
| **Copper Spoon event studio** (new view) | 78,136 | 72 | 7.1M | 514 |

- **The other buildings' views are unchanged** (within a few draw calls, as between any two runs).
- **The Copper Spoon entrance:** 287 draw calls at version 32, 320 now; about 644,000 triangles
  (615,000). Through the windows you see the tasting table, so its new place settings count here.
- **The place settings were made cheaper before you saw them.** At version 34 the glasses' bowls
  and the spoons' bowls were stretched sphere shapes, which the renderer can't group: in the
  tasting room view the ten settings cost 44 draw calls. Version 35 builds them from plain ball
  and cylinder shapes, which it groups. In the tasting room that took 125 draw calls down to 113, and at the entrance 336 down to
  320. The settings look the same (a round goblet and a champagne flute).
- **The generated dishes:** about 30,000 triangles and 5 draw calls for all ten plates.
- **The event studio's new display** (the moulded wall, stands and balloons) is about 4,000
  triangles and 1 draw call.
- **Draw calls stay low everywhere:** 64–413 without shadows.

**Texture memory** (fresh Studio session each time, read at load and after two minutes):

| Run | At load | After two minutes |
|---|---|---|
| Version 32 (as built) | 130 MB | 153 MB |
| Version 34 (refinements) | 128 MB | 147 MB |
| Version 35 (glasses rebuilt from plain shapes; no new images) | 134 MB | 161 MB |

- **The 8 new generated props add 8 images**, about 1.3 MB each compressed, about 10 MB
  together. The flower wall's image is no longer used in the world.
- **Versions 34 and 35 differ by 14 MB after two minutes with the same images.** That's Studio's
  usual drift between sessions, so the refinements' cost is best read as "about 10 MB", the images
  themselves.
- **The Copper Spoon now uses 41 images, 27 of them nowhere else in the world.**

**The two dogwoods: recorded for a future district-wide performance pass** (confirmed
2026-12-16). They're the approved StoreDogwood
model, 212 pieces each (424 of the building's 2,399). From the entrance they're about 161,000
triangles but only 2 draw calls, because the pieces repeat. They stay exactly as they are. For
later, recorded here only:
- **One shared tree:** all the game's dogwoods could become one reusable package (or a single
  mesh with the same look), so each copy costs one object instead of 212 parts.
- **The rule:** same leaves, same colour, same shape and size; nothing thinned or simplified. This
  needs your approval first, and it would apply wherever the dogwood is used, not only here.
- **When:** in a district-wide performance pass later, for every dogwood at once. Nothing changes
  now.

**Lighting:** one more light, the warm spotlight over the dessert table (17 in the building, none
casting a shadow).

**No particle effects.**

**On your phone:** not measured yet; still due at the next phone check.

### Version 32 (2026-12-16): The Copper Spoon built

**Geometry:**

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 28,727 (+2,152) | 9,027 (+562) | 362 (+16) | 43 (all in Maplewood) |
| Westbridge | 14,902 (+2,154) | 3,515 | 233 (+16) | **0** |
| Commerce Park | 8,854 (+2,154) | 1,239 | 153 (+16) | 0 |
| The Copper Spoon | 2,152 (1,351 outside, 801 inside) | 562 (424 the two dogwoods, 44 the herb beds, 26 the parked van, 63 inside) | 16 | 0 |

- **Commerce Park's two extra parts** are the parking walkway, cut for the curb ramp at the moved
  accessible stall.
- **The two dogwoods are 424 parts** (212 each, the existing StoreDogwood model you approved).
  Without them the outside is 927 parts, at the top of the 600–900 budget. The inside is within
  800–1,200.
- WB Produce, Harvest Foods, Brightwater Linen and Star Laundry are unchanged.

**Rendering** (Studio playtest in a fresh session; triangles and draw calls without shadows, then
the shadow pass):

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Service Road, the docks | 1,005,913 | 275 | 13.8M | 597 |
| Commerce Park from above | 734,889 | 410 | 8.7M | 478 |
| Harvest warehouse | 133,425 | 63 | 3.1M | 421 |
| Brightwater entrance | 327,190 | 205 | 0 in this run | — |
| Brightwater warehouse | 193,430 | 182 | 6.9M | 485 |
| Star Laundry entrance | 1,190,187 | 253 | 10.4M | 560 |
| Star Laundry wash floor | 71,699 | 146 | 0 in this run | — |
| **Copper Spoon entrance** | 614,778 | 287 | 12.0M | 558 |
| **Copper Spoon kitchen hall** | 36,648 | 78 | 3.1M | 438 |

- **The Copper Spoon entrance, 615,000 triangles and 287 draw calls.** Hiding things one at a time
  on the test screen shows where they come from:
  - **The two dogwoods:** about 161,000 triangles, but only 2 draw calls.
  - **The interiors** seen through the windows: about 59,000 triangles and 31 draw calls.
  - **The building as a whole hides more than it costs:** with it hidden, the view reads
    1,256,000, because it blocks the scenery behind it.
  - **Signs and lettering** (the UI pass) are 172 of the 287 draw calls here (128 at Star
    Laundry's entrance). The Copper Spoon has 51 lettered signs and labels, the herb-bed labels
    among them.
- **Inside the kitchen hall it's light:** 37,000 triangles and 78 draw calls.
- **From above, The Copper Spoon adds about 76,000 triangles and 66 draw calls** (with it hidden:
  662,000 and 346). That view is now the highest in draw calls, at 410 against about 600 as the
  reference point.
- **The Service Road view** is up 7,000 triangles and 11 draw calls since version 30.
- **Draw calls stay low everywhere:** 63–410 without shadows.

**Texture memory** (fresh Studio session, as set at version 31): **130 MB at load, 153 MB after
two minutes** (118 and 126 at version 31).
- **New images:** 21 of the 39 on Copper Spoon's meshes are new to the world:
  - **15** are the generated props, one each: the cake, cupcakes, cupcake tray, macarons,
    centrepiece, chafer, chair, chandelier, display case, decorating turntable, flower wall, mixer,
    range, combi oven and deck oven.
  - **6** belong to existing game models not otherwise in the world when measured: the lounge
    sofa and armchair, the terrace dining set, and three on the game's van (its tyres).
- **What they cost:** if the generated images are 1024 × 1024 like Star Laundry's, they take
  about 1.3 MB each compressed (as on most devices), about 20 MB together, and up to 5.3 MB each
  uncompressed. The rise over version 31 (+11 MB at load, +27 MB after two minutes) fits the new
  images, though Studio's figure also moves between sessions.
- **If phone memory is tight later:** the small table-top props (macarons, cupcakes, chafers, the
  centrepiece and cakes) could use 512 × 512 images, a quarter of the memory, hardly visible at
  their size. That's a visual change, so only with your approval; not done.

**Memory** (Studio, the player's side; for comparing checkpoints only): textures 141 MB at the end
of the views, meshes 37 MB, parts 32 MB, physics 230 MB, instances 152 MB, terrain 44 MB,
interface 40 MB; total 4,024 MB (the fresh session's editor included).

**Instances on the player's side:** 61,702 (58,990 at version 30).
- Parts 17,999, meshes 10,591, unions 1,308, models 7,643.
- Surface appearances 1,188.
- The dogs' 9,550 animation keyframes are unchanged.

**Lighting:** The Copper Spoon adds 16 plain lights (5 outside, 11 inside); none casts a shadow.
Some fixtures glow without a light inside: the 15 festoon bulbs, the second hood strip, the heat
lamps, the entrance lanterns and the displays. Westbridge's 233 lights still include **no** shadow casters.

**No particle effects.**

**On your phone:** not measured yet; due at the next phone check.

### Version 31 (2026-12-16): Star Laundry approved

- **Counts unchanged:** the approval checks moved carts, tables and pallets only, so Star Laundry
  is still 1,609 parts and 24 lights.
- **The steam** now runs only within 300 studs: on near the building, off from Maplewood's park.

**Texture memory study (fresh Studio session, asked 2026-12-16).** Version 30 read 143 MB of
textures against 75 MB at version 29.

*Method:* Grind Line Test was closed and reopened, so nothing was cached from earlier work. A
playtest started before any photos. Texture memory was read on the player's side as the camera
moved through the fixed views, with Star Laundry's four views last.

*Results:*
- **Textures load with the world, not with what's on screen.** 118.4 MB as soon as the world had
  loaded, before any view. Flat through all nine views (+2 MB on Star Laundry's soiled side), and
  125.9 MB after about two minutes. Everything streams in, so the figure covers all of Westbridge
  and Maplewood wherever the camera is.
- **What Star Laundry adds:**
  - **No new materials:** every material it uses is already used elsewhere.
  - **Four new images,** one per generated machine (washer, dryer, boiler, press). Each is 1024 ×
    1024: about 5.3 MB uncompressed, about 1.3 MB compressed as on most devices. **At most about
    21 MB together.**
- **Removing a building doesn't free its textures:** removing Star Laundry on the test screen left
  texture memory unchanged after 30 seconds, because the engine keeps textures cached. So Studio
  can't measure one building's share by taking it away.
- **Studio's figure moves between sessions.** The same place reads anywhere from 75 to 143 MB
  depending on the session. Star Laundry's own images explain at most about 21 MB of the rise.

*What happens now:*
- **The phone check** (Developer Console, Memory tab) is the measure that counts.
- **Each checkpoint** reads texture memory the same way from now on, so the figures compare: a
  fresh session, read at load and again after the views.
- **Baseline (version 31):** 118 MB at load, 126 MB after two minutes.
- **If phone memory is tight later:** the four machine images could be reduced to 512 × 512, a
  quarter of the memory and slightly softer up close. That's a visual change, so only with your
  approval; not done.

### Version 30 (2026-12-16): Star Laundry built

**Geometry:**

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 26,575 (+1,614) | 8,465 | 346 (+24) | 43 (all in Maplewood) |
| Westbridge | 12,748 (+1,616) | 2,953 | 217 (+24) | **0** |
| Commerce Park | 6,700 (+1,612) | 677 | 137 (+24) | 0 |
| Star Laundry | 1,609 (1,020 outside, 589 inside) | 290 (277 of them the garden's plants and birches) | 24 | 0 |

WB Produce, Harvest Foods and Brightwater Linen are unchanged.

**Rendering** (Studio playtest; triangles and draw calls without shadows, then the shadow pass):

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Service Road, the docks | 998,801 | 264 | 12.7M | 410 |
| Commerce Park from above | 653,461 | 334 | 8.1M | 405 |
| Harvest warehouse | 127,289 | 59 | 0 in this run (2.5M in the run before) | — |
| Brightwater entrance | 326,478 | 184 | 8.5M | 455 |
| Brightwater warehouse | 192,299 | 160 | 6.3M | 399 |
| Star Laundry entrance | 1,189,478 | 233 | 9.8M | 478 |
| Star Laundry wash floor | 70,967 | 126 | 6.7M | 426 |

- **Shadow figures vary from run to run.** The shadow map isn't redrawn every frame, so a view
  can read 0 in one run and millions in the next (the Harvest warehouse and the view from above
  swapped between the two runs today). Compare the other columns.
- **A see-through fixed before the review.** In the first measurement the Service Road view was
  1,541,461 triangles and 377 draw calls. Star Laundry's barrier wall had an opening for each
  washer. The narrow pieces between them let the game treat the building as see-through, and it
  drew the scenery behind it. The wall now runs unbroken behind the washers, out of sight inside
  their bodies: **998,801 triangles and 264 draw calls**. With the old greybox block in Star
  Laundry's place the view reads 961,666, so the finished building costs about 37,000 more there.
- **Star Laundry entrance, 1.19M triangles:** the highest view so far, but mostly not the
  building. To the east, beside it, the view runs on to the Commons and the town entrance; hiding
  the Commons alone saves 537,000. A solid block in the building's place would read 1,033,000. The
  rest, about 156,000, is seen through the office's glass corner (its south and east windows;
  covering the east windows alone saves 108,000). If phone frame rate is low there, blinds in the
  office's east windows are the option (a visual change, so it needs your approval). Not done.
- **Brightwater entrance up 73,000 since version 29:** Star Laundry's front garden (the birches
  and plants), seen past Brightwater's corner; hiding the garden brings the view back to about
  266,000. The building itself hides more than it shows: with it hidden the view reads 565,000.
  The trees and planting stay.
- **Inside Star Laundry, the wash floor is light:** 71,000 triangles and 126 draw calls.
- **Draw calls stay low everywhere:** 59–334 without shadows, against about 600 as the reference
  point.

**Memory** (Studio, the player's side; for comparing checkpoints only): textures 143 MB, meshes
43 MB, parts 30 MB, physics 227 MB, instances 152 MB, terrain 46 MB, interface 39 MB; total 2,953
MB.
- **Textures** read 143 MB, up from 75 MB at version 29. Star Laundry brings only four new
  textures, one per generated machine. Studio's texture figure also holds what the editor has
  displayed during the session (many review photos today), so it can't be split exactly here. The
  phone check gives the real figure.

**Instances on the player's side:** 58,990 (what had streamed in at the time).
- Parts 16,442, meshes 10,029, unions 1,308, models 7,233.
- Surface appearances 1,184.
- The dogs' 9,550 animation keyframes are unchanged (see version 29).

**Lighting:** Star Laundry adds 24 plain lights; none casts a shadow. To keep the count down,
some fixtures glow without a light inside: two of the four high bays over folding and packing, and
two of the office's four ground-floor panels. Westbridge's 217 lights still include **no** shadow casters.

**New effect:** a faint steam plume from Star Laundry's two stacks (two particle emitters, 3
puffs a second each). Shown for your approval with the building.

**On your phone:** not measured yet; due at the next phone check.

### Version 29 (2026-12-16): WB Produce, Harvest Foods and Brightwater Linen built

**Geometry:**

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 24,961 | — | 322 | 43 (all in Maplewood) |
| Westbridge | 11,132 | — | 193 | **0** |
| Commerce Park | 5,088 | — | 113 | 0 |
| WB Produce | 1,476 | 73 | 22 | 0 |
| Harvest Foods | 1,595 (727 outside, 868 inside) | 54 | 26 | 0 |
| Brightwater Linen | 1,284 (626 outside, 658 inside) | 86 | 28 | 0 |

**Rendering** (Studio playtest; triangles and draw calls without shadows, then the shadow pass):

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Service Road, the docks | 950,023 | 204 | 12.2M | 397 |
| Commerce Park from above | 640,486 | 323 | — (none drawn from that height) | — |
| Harvest warehouse | 127,289 | 59 | 2.5M | 316 |
| Brightwater entrance | 253,461 | 160 | 7.5M | 394 |
| Brightwater warehouse | 189,818 | 155 | 5.4M | 373 |

- **Draw calls are low everywhere** (59–323 without shadows, against about 600 as the reference
  point, and 1,174–3,999 in Maplewood's views with shadows). With shadows the worst Westbridge view
  is about 600, still below Maplewood's lightest.
- **Triangles:** the Service Road view is about 950,000 without shadows, a little over the
  reference point. It is a long sightline down the road, almost all solid geometry (934,000). If
  phone frame rate there is low, the next step is a view audit: which models in that view cost
  the most.
- **Shadows** are the biggest cost, as in Maplewood (Milestone 4G). They stay, as approved.

**Memory** (Studio, the player's side, so the totals include the editor and the server; for
comparing checkpoints only): textures 75 MB, meshes 48 MB, parts 28 MB, physics 215 MB,
instances 150 MB, terrain 46 MB, interface 37 MB; total 3,168 MB.

**Instances on the player's side:** 58,795.
- Parts 15,198, meshes 9,873, unions 1,296, models 6,988.
- Values 4,685.
- Surface appearances 1,053.
- **9,550 animation keyframes (poses):** the three dogs' animations, kept as editable keyframe
  sequences in ReplicatedStorage, so every player downloads them. An opportunity for later, not
  acted on: as uploaded animations they would be a few small references instead. Needs your
  approval, since it touches Maplewood's dogs.

**Lighting:** none of Westbridge's 193 lights casts a shadow (every building uses plain point and
spot lights), so lighting adds very little. All 43 shadow-casting lights in the place are outside
Westbridge, in Maplewood, and stay as approved.

**On your phone:** not measured yet for these buildings; due at the next phone check.
