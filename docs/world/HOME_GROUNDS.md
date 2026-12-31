# The grounds of the apartments, the townhomes and Willow Crescent's fronts (Residential, 2026-12-28)

For Level 15's whole properties (`docs/gameplay/LEVEL_15_IDEAS.md` section 1; `APPROVALS_2026-12-28.md`). The figures are in
`tools/westbridge-build/HomeGrounds.luau`, in the form `Config/WorkSites` and `Config/Leaves` use, ready for Gameplay to move there.
Picture: `westbridge/46-home-grounds.svg`.

- **No plant comes out or moves, and nothing on the map changes.**
- **From the builders, not from Studio yet.** Marks are counted by JobService's own rule (2-stud cells, clear from 0.05 over the grass up to 4.5).
  The same count at Willow Crescent gives 841, 624 and 701 where Studio counted 802, 611 and 632, so expect Studio's to be 2 to 11% lower.
- **Checked:** every mark on grass; every weed on soil; every plant one the builders place; a clear place to stand for every plant, weed and
  window. 0 wrong.

## 1. Linden Court Apartments

| Stop | What | Size | In `HomeGrounds` |
|---|---|---|---|
| The courtyard | the lawn, in five pieces round the walks | **1,050 marks** (680, 135, 80, 50, 105) | `APARTMENT_LAWN` |
| | leaves under the five trees | 155 spots if every one is used | `APARTMENT_LEAVES` |
| The flower beds | the borders at both entrances: 4 beds | **43 plants** to water, 62 places for weeds | `APARTMENT_BEDS` |
| The residents' parking | litter in the 14 spaces, never the aisle or the hatched strip | 210 places 3 studs apart | `PARKING` |
| | the walk beside it, washed | about 350 square studs | `PARKING_WALK` |

- **The lawn's south edge is z -918.** The grass runs on a little lower beyond it, toward the Linear Park; that isn't the courtyard's.
- **Not counted:** the low hedges behind the blocks (12 and 11 boxwoods) and beside the parking (5). A player can reach them, but they aren't at
  an entrance.

## 2. The townhomes

| Stop | What | Size | In `HomeGrounds` |
|---|---|---|---|
| The long lawn | either side of the path across it | **363 marks** (178, 185) | `TOWNHOME_LAWN` |
| | leaves under the six birches | 192 spots if every one is used | `TOWNHOME_LEAVES` |
| The gardens | the 14 front gardens' beds and the lawn's two end beds | **52 plants** to water, 40 places for weeds | `TOWNHOME_BEDS` |

- **The front gardens are railed off.** A 1.1 wall with a railing to 2.6 runs along each, and the stoop's rail closes the inner side, so nobody
  walks in. They are worked over the railing, from the walk: `from` is where to stand, 1.1 out from the garden's edge.
  - **Water:** the can reaches (4.0). The three plants are 3.4 apart, so the player steps sideways along the railing.
  - **Weeds:** the trowel's 2.6 doesn't quite reach. The two in each bed are on its near side, up to 2.8 from `from`: this step needs a `reach` of
    about 3.4 there.
- **`y` is 0.26 on the lawn, though the grass is at 0.30.** The path, the benches' pads and the birches' rings are only 0.02 to 0.04 over the
  grass, and the mowing looks for solid things from 0.05 over `y`. At 0.30 it would grow grass on them.
- **Leave out** the plants in window boxes and on terraces, and the boxwoods inside the gardens.

## 3. Willow Crescent: the ground floor front windows

**All 18 can be washed from outside, two at each house, standing on the porch.** (`CRESCENT_WINDOWS`)

| | The kitchen's window | The living room's |
|---|---|---|
| Glass | 7.1 × 4.9 | 5.6 × 4.9 |
| Top over the feet | 7.2 | 7.2 |
| Marks (1.5 apart) | 15 | 12 |

- **27 marks a house, 81 a stop,** the same at all three stops.
- **Where to stand: 2.5 out from the glass, on the porch deck (2.0).** Farther out, the porch's railing and columns are in the way: 3.5 to 5 are blocked.
- **By name:** the glass is `Shell/Window.Kitchen.1/Glass` and `Shell/Window.Living.1/Glass` in each home's model. Take only these two. A search for
  every pane also finds the side windows and, at 2, 5 and 8, a sliver of glass over the front door (4.2 × 0.4).
- **The way up** is the porch steps, 5.2 wide, in the middle. Nobody goes into a home.
- **Before moving a porch, its steps or its columns, tell Gameplay.** The gold trail knows the way by number: up the steps, then along the porch, 1.9
  out from the glass (Gameplay, 2026-12-29). Making the railings solid between their bars doesn't guide it: the route finder doesn't see a railing
  0.48 thick, whatever its collision, so they stay as built (PreciseConvexDecomposition).
- **For later houses:** leave more than 2.8 between a wall and a column's foot where the trail should pass. A player fits through 2.8, but the
  route finder loses it at a house turned at an angle (Executive Development, 2026-12-29).
- **Leaves:** each front lawn has two trees; their trunks are in `CRESCENT_TREES`. The lawns are the `FrontLawn` markers the mowing uses.

## 4. Still to check in Studio

- The marks, counted by the job itself, and each stop's time.
- Weeding and watering over a townhome's railing, with a wide and a tall character.
