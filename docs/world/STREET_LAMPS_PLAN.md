# Street lamps: fewer in the park and at the run's meeting spot, and off the sidewalks into the grass

World Development's plan, 2026-12-24. The survey is done (read only, in Edit). The builders in
`tools/westbridge-build` and `src/kit/Park.luau` are changed.

**Done in Grind Line Test (World's Studio turn, 2026-12-24, Edit only, not saved):** all of it, as
written below, the boulevard's 11 included (their rows looked even in the pictures). The final check
found 106 StreetLamps in Workspace, the 11 taken out in `ServerStorage.GreyboxReplaced.StreetLamps`,
28 of 28 moved lamps standing on grass at their new spots, Maplewood Park down to 8, and the two
unlit lamps at (±37, −1238) unchanged. The kit copies (8 WestbridgeKit modules, GrindLineKit.Park)
equal the disk.

## What Julie asked for

Julie, after testing version 123 (2026-12-24), verbatim: "in maplewood park there are way to many
lights. can we take a few out. also in the westbridge running meeting spot there are way too many
lights and they need to be thinned out as well. also while we are looking at the lights around town
can we move the ones that are on the sidewalk but have grass near them into the grass?"

That approves removing and moving those lamps. It doesn't cover trees, planting, other furniture, shop
lighting or the Lighting settings, so none of those change. `Lighting.ClockTime` stays at 15.6.

## The totals

The place has 117 StreetLamps.

| What happens | Lamps |
|---|---|
| Taken out: Maplewood Park 6, the meeting spot 5 | 11 |
| Moved off the paving into the grass beside it | 28 |
| Stay where they are, beside grass (each one's reason is in section 3) | 16 |
| Already in the grass (the park's other 8, the Commons Loop, Linden Court, the Service Road) | 32 |
| Paving all round, so they stay | 24 |
| The bridge's own lamps, which stay | 6 |

After the build turn, 106 lamps light the town. None is taken out for doubling at a corner: no two
lamps end up doubled anywhere. The nearest pair is the boulevard's east lamp at −386 and the
bridge's first lamp, 13.7 apart, the bridge's own spacing.

Two lamps have no light switched on: the Enterprise Center forecourt's pair at (±37, −1238). Both have
paving all round, and neither changes.

## How it's done

- **The builders and Studio change together,** so a rebuild can't bring the old lamps back:
  - Each lamp list or lamp loop in a builder is changed to the new spots.
  - In Studio, only the lamps themselves change. Nothing else is rebuilt.
- **A lamp that goes** is set aside in `ServerStorage.GreyboxReplaced/StreetLamps`, never deleted.
- **A lamp that moves** is the same model, moved to its new spot: post, bulb and light together.
  - It moves down by the walk's height too (0.8 to the grass's 0, or 0.3 on Lakeside's front
    lawn), so its foot sits on the grass. That gives the same result as the builder placing it there.
- **The builders still find each lamp's spot on the walk first,** with the same checks as before, so a
  rebuild has the same lamps. Then a lamp listed for the grass is placed there instead.
- **The street trees in a rebuild don't change.** The trees are planted after the lamps, with a check
  2.5 round each trunk. Every moved lamp is at least 6 from a trunk, and the boulevard's trees are at
  x ±37, 5.75 from the lamps' new line, so no lamp reaches a tree's check.
- **In Studio:** one undo step per group. Edit only, no save, no playtest.

## 1. Maplewood Park: 14 lamps, 8 stay and 6 go

The 14 lamps are 13 in `Park.Furnishings` and one at the playground. They're set out in
`src/kit/Park.luau` (`furnishings`, and the playground's `lamp`). The entrance, the promenade, the
plaza's cross paths, the loop's far end by the gazebo, the playground and the side path stay lit.

| Lamp | Where | Stays or goes | Why |
|---|---|---|---|
| (−156.2, −42) | the entrance, west of the promenade | **stays** | the entrance pair |
| (−143.8, −42) | the entrance, east | **stays** | the entrance pair |
| (−156.5, −49.1) | the loop's near end, by the promenade | **goes** | 7 from the entrance lamp; the entrance pair lights the loop's end |
| (−156.2, −76) | the promenade, west | **goes** | one is enough halfway down the promenade |
| (−143.8, −76) | the promenade, east | **stays** | halfway between the entrance and the plaza |
| (−134.2, −101.6) | the plaza, by the east cross path | **stays** | lights the plaza and the east path to the loop (16 to the loop) |
| (−156.4, −92.2) | the plaza, by the promenade | **goes** | two of the plaza's four are enough |
| (−165.8, −114.4) | the plaza, by the west cross path | **stays** | lights the plaza and the west path to the loop (16 to the loop) |
| (−143.6, −123.8) | the plaza, by the gazebo path | **goes** | two of the plaza's four are enough |
| (−143.5, −166.9) | the loop's far end | **goes** | almost on top of the gazebo's east lamp (0.6 apart) |
| (−143.5, −167.5) | the gazebo, east | **goes** | one gazebo lamp is enough; it doubled with the loop's |
| (−156.5, −167.5) | the gazebo, west | **stays** | the gazebo, the loop's far end (7) and the Evening Social's meeting point |
| (−106.6, −46) | the side path to Main Street | **stays** | the side path's only lamp |
| (−103.4, about −105) | the playground's gate | **stays** | the playground |

The builder change, in `furnishings`: the promenade keeps both lamps at −42 and the east one at −76;
the plaza keeps its lamps at 22° and 202° (two of the four); the loop's two lamps go; the gazebo keeps
its west lamp. The side path's and the playground's don't change.

The Maplewood run's banner (−150, −84) is 8 from the promenade lamp that stays, and stands in front
of it. Its meeting point at the fountain and the Evening Social's at the gazebo stay lit.
`Park.luau` is a `src/kit` file, so its disk copy and Studio's change in the build turn, with
matching check sums, and it's listed under "Next save".

## 2. The Westbridge run's meeting spot: 10 lamps, 5 stay and 5 go

Taken as one group, x 40 to 186 and z −452 to −520. Three builders place them:

| Lamp | Builder | Stays or goes | Why |
|---|---|---|---|
| (52, −451.7) | Gateway Drive's walk (`CommercePark.luau` streetscape) | **stays** | Gateway's lamp every 80 |
| (132, −451.7) | Gateway Drive's walk | **stays** | Gateway's lamp every 80 |
| (40, −459) | the club plaza's Gateway edge (`Commons.luau` clubPlaza) | **goes** | 14 from Gateway's lamp at x 52 |
| (96, −459) | the club plaza's Gateway edge | **goes** | between Gateway's two, 7 in from the walk |
| (134, −459) | the club plaza's Gateway edge | **goes** | 7 from Gateway's lamp at x 132 |
| (186, −459) | the club plaza's Gateway edge, east end | **stays** | the east end, 54 past Gateway's lamp at 132 (Gateway's row stops there) |
| (96, −502) | the club plaza's arch edge | **goes** | 23 from the Loop's lamp at (82, −520) |
| (186, −502) | the club plaza's arch edge, east end | **goes** | 45 from the Loop's lamp at (145, −520), and the plaza's east end has its other |
| (82, −520) | the Commons Loop, inside the loop's south side (`Commons.luau` loop) | **stays** | the nearest to the running arch (20) and the start |
| (145, −520) | the Commons Loop | **stays** | the Loop's lamp every 63 |

- **What's left:** a lamp every 80 or so along Gateway (x 52, 132 and the plaza's end at 186), and
  every 63 along the Loop's side (x 82 and 145). The two rows are staggered across the plaza.
- **The run's banner, the arch and the start:**
  - No lamp stands in front of them. The countdown banner at (62, −502.5) still has none within reach.
  - The banner's lettering is partly self-lit (LightInfluence 0.6).
  - The nearest lamp to the arch, (82, −520), stays.
- **None of the five that stay moves into the grass.** Gateway's two have the plaza's paving behind
  them. The plaza's (186, −459) is the meeting spot's own lamp on the plaza; the nearest grass is 7
  out, past the plaza's edge ramp, so it stays on the plaza. The Loop's two are already on the lawn.
- **The builder change:** `Commons.clubPlaza`'s six lamps become one, (186, −459).

## 3. Around town: off the paving into the grass

**The rule:**
- A lamp on paving with grass beside it moves into that grass: straight out from the walk, 1.25 past
  the paving's edge.
- If that spot is blocked, the lamp tries along the walk, every 2 up to 8 either way, then 2 and 3 in
  from the paving's edge.
- Each row stays in one line, and the boulevard's two sides move together, so each pair still faces
  across the road where it does today.
- A spot is blocked by:
  - anything visible in the lamp's column, up to 15 and 1.5 round it (the lamp is 13 tall). That
    includes a street tree's crown hanging lower than 15; a crown higher up doesn't block it;
  - a building or a greybox block over it, or a wall or a trunk within 1.5;
  - within 2.5: a bed or its plants, a sign, a fence, a bench, a post, a driveway apron or a kerb ramp;
  - another lamp within 8;
  - grass narrower than the lamp's foot.
- A job's area in Config (WorkSites, Grounds and the rest) means it stays.
- Lamps with only paving beside them stay. Lamps already in the grass stay.

### The 28 that move

| Group | Lamp today | New spot | How far along the walk |
|---|---|---|---|
| Gateway Drive, south walk (z −418.3) | x −572, −252, −92, 52, 132, 212, 452, 532 | the same x, z −412.75 | straight out |
| | x −492 | (−494, −412.75) | 2 west, clear of a street oak's crown |
| | x −332 | (−336, −412.75) | 4 west, clear of a street oak's crown |
| | x 292 | (284, −412.75) | 8 west, clear of a street maple's crown |
| Gateway Drive, north walk (z −451.7) | x −292 | (−292, −457.25) | straight out |
| Commerce Way, north walk (z −786.7) | x −372 | (−372, −792.25) | straight out |
| Commerce Way, south walk (z −753.3) | x −532 | (−538, −747.75) | 6 west, clear of the Copper Spoon's terrace |
| | x −452 | (−456, −747.75) | 4 west, clear of the driveway apron |
| | x −292 | (−286, −747.75), on Lakeside's front lawn (0.3) | 6 east, clear of the Tent Yard's fence |
| The boulevard, west (x −25.3) | z −698 | (−31.25, −698) | straight out |
| | z −584 | (−31.25, −586) | 2 north, clear of the bed's mulch |
| | z −308 | (−31.25, −302) | 6 south, clear of a street oak's crown |
| | z −251 | (−31.25, −243) | 8 south, clear of a street oak's crown |
| The boulevard, east (x 25.3) | z −698, −641, −527, −386 | x 31.25, the same z | straight out |
| | z −584 | (31.25, −586) | 2 north, to face the west lamp |
| | z −308 | (31.25, −302) | 6 south, clear of a street oak's crown and facing the west lamp |
| | z −251 | (31.25, −243) | 8 south, facing the west lamp |
| Town Hall's forecourt, west (−185.3, −458) | | (−188.35, −458) | 1.25 past the forecourt's limestone edge |

- The boulevard's east lamp at −386 is about 3 from the Westbridge run's route checkpoint at
  (28.5, −385). It moves off the walk the runners use, so the route is clearer than before.
- The Town Hall lamp's new spot is outside Mrs. Bennett's lawn.

### The 16 that stay beside grass, and why

| Lamp | Why it stays |
|---|---|
| Gateway Drive, south walk, x −172 and 372 | a street maple's crown hangs over every spot in the grass, 8 either way and 3 in (as low as 3 to 5 up) |
| Commerce Way, north walk, x −532 | the same: Sawyer Lumber's maple, as low as 6 up |
| The boulevard, west, z −641, −527, −467 and −386 | the same: the street trees' crowns, 5 to 9 up, over every spot. Each east lamp facing them still moves, at the same z, except −467 (below). |
| Gateway Drive, north walk, x −52 | the grass behind it is a stud wide, then the Town Hall lawn: Mrs. Bennett's mowing job (WorkSites), which lamps keep clear of |
| Town Hall's forecourt, east (−99.7, −458) | the same lawn, with the ramp's sign beside it |
| Commerce Way, x −132 and −52, both walks (4) | the grass behind them is under greybox blocks still to be built (the 18 shops and the bank branch, and the unassigned infill). **To move when those buildings are built** (Executive Development, 2026-12-24): each goes into the grass behind it, by the same rule, in the turn that builds its block. |
| The Community Center's forecourt, (25.6, −130) and (25.6, −106) | the pair by the portico, on the forecourt. The lawn round them is the Community Center grounds (the grounds cleanup job's area, Config/Grounds), with the monument sign and the flower beds beside it. |
| The club plaza, (186, −459) | the meeting spot's own lamp (section 2); the grass is 7 out, past the plaza's edge ramp |

Moving a tree would free the crown-covered spots, but trees aren't part of Julie's approval.

**Approved to build with these 16 staying** (Executive Development, 2026-12-24): "Julie's request
covers the lamps only, so no tree, bed, sign or job lawn changes for them."

### The 24 with paving all round, which stay

- Maplewood's Main Street: 5, on the shop sidewalk.
- The Academy's frontage walk: 6.
- Gateway Drive's north walk: 6, with lots, aprons and the club plaza behind them (x −532, −452, −372,
  −132, 52 and 132).
- Commerce Way: 3 (north −452 and −292, south −372).
- The boulevard's east lamp at −467, with the club plaza behind it.
- Sawyer Lumber's parking lamp.
- The Enterprise Center forecourt's pair, the two with no light.

### The builder changes

- `CommercePark.luau` streetscape: `lampRow` takes the grass line (1.25 behind the walk's 5) and the
  lamps that go there, each with its shift along the walk.
- `Entrance.luau` boulevard: `TO_GRASS` lists, for each side, the lamps that go into the grass
  (x ±31.25) and the z each goes to.
- `TownHall.luau`: the west lamp at the forecourt's edge goes to `x0 − 1.85` on the grass.
- `Commons.luau` clubPlaza: one lamp, (186, −459) (section 2).
- `src/kit/Park.luau`: section 1's list, in the build turn.

## The Studio survey (read only, done)

A read-only script, kept with World's scratch work, ran in Edit during QA's playtest (2026-12-24),
chunked, with no captures and nothing left in the place. For each StreetLamp it measured:
- the ground under it;
- the nearest grass in 8 directions, and where the road is;
- each candidate spot in the grass: the ground there, the lamp's column, walls, trunks, beds, signs,
  fences, aprons and ramps nearby, and the other lamps;
- the Config points and areas nearby.

The street trees' leaves were measured by their collision shape, which follows the crown's outline.

## The build turn

One turn, after Transport & Logistics' turn. Edit only, no save, no playtest. `ClockTime` stays at 15.6
and no Lighting setting changes.

1. The before pictures, by day:
   - Maplewood Park from above the entrance;
   - the club plaza and the running arch;
   - one stretch of Gateway Drive's south side, by the greenbelt;
   - the boulevard looking along its length, from about z −700 north to −386, both sides in view
     (Executive Development, 2026-12-24). On the west side four lamps stay on the walk between ones
     that move, and three of them face an east lamp that moves, so Julie sees how the uneven rows
     look.
2. The builders' Studio copies (`WestbridgeKit` CommercePark, Entrance, TownHall and Commons) and
   `src/kit/Park.luau` (disk and `GrindLineKit.Park`) are synced, with matching check sums.
3. The lamps change, one undo step per group: the park's 6 set aside, the meeting spot's 5 set aside,
   then the 28 moved. The boulevard's 11 go last. If its uneven rows look wrong in Studio, they stay
   where they are today, the rest is finished, and the boulevard's picture goes to Executive
   Development for Julie.
4. A check: 106 lamps in Workspace, 11 in `GreyboxReplaced/StreetLamps`, each moved lamp at its spot
   on the grass, and the two lamps without light unchanged.
5. The after pictures, the same four views.

Then the plan, the builders and `Park.luau` are committed (World's files only), and the changed
modules are listed under "Next save" with their sha1s.
