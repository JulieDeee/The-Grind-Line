# Walking Bridge Square (QA, 2026-12-28)

QA's walk through the square World built (`Workspace.Westbridge.BridgeSquare`, World's note: section 3.6 of
docs/world/OUTDOOR_SPACES_AND_CORNER_SHOP.md), following [NEW_PLACES_WALK_CHECKLIST.md](NEW_PLACES_WALK_CHECKLIST.md).
It also covers the shop's new inside round (item 18).

It was one Play from 03:50, with no save. Studio held version 150 plus items 18 and 19. Edit was the same after
the Play:
- 510 scripts, with the same sample sum;
- the square's 930 parts, the shop's 1,130 and the park's 1,085;
- no QA_ or GP_ objects;
- the simulator back on "default".

**How it was walked:**
- **Moving:** walking only (Humanoid MoveTo, with physics). Moving from one test spot to the next was by teleport.
- **Phones:** the iPhone 17 Pro sideways first, then the iPhone 7 sideways.
- **Bodies:** the usual one (all scales 1, body type 0), and the widest, which is also the tallest (height 1.05,
  width, depth, body type and proportion 1).

**Verdict: no blocker.** Every way in, round and out passes with both bodies. Two findings are below; neither
traps anyone.

## Ways in and the crossings: passed
| What | Result | What was seen |
|---|---|---|
| The boulevard's way in, between the bollards at x 37 | **Passed** | From the boulevard's sidewalk through all three gaps (z −960.8, −966, −971.2), both bodies, both phones. The pavers are level with the sidewalk (0.8) |
| The mid-block bollards at z −1022.6 | **Passed** | Through the gap at x 111 and the ones at x 106.2 and 115.8 |
| MarketSquare, over Market Street at x 111 | **Passed** | Down the kerb ramp (0.8 to 0.24), over, up the far ramp, and back, both bodies, both phones. It lands on Market Street's far sidewalk, 5 wide, in front of the unassigned greybox infill. That sidewalk walks both ways |
| MarketEast, over Market Street at x 27 | **Passed** | There and back, both bodies |
| BoulevardMarketSouth, over the boulevard at z −1021 | **Passed** | Kerb ramp to kerb ramp (±26.1) and back, both bodies, both phones |
| Pathfinding across the square | **Passed** | Boulevard's sidewalk to the event space (30 waypoints), and the event space to Market Street's far sidewalk (25), iPhone 7, no stall |

## Inside the square: passed
| What | Result | What was seen |
|---|---|---|
| The fountain's ring | **Passed** | Eight points at r 14 round (111, −966), both bodies, no stall, no jump |
| The sitting area | **Passed** | West to east between the rows (z −992), north to south between the sets (x 62, 72, 82), along the benches between the chairs and the benches (2.8 clear, z −1002.3), and in front of the benches. Both bodies, both phones. The jumps here are the maples' (finding 2) |
| The south walk (z −920) and the walk past the planters (z −944) | **Passed** | West end to east end, no stall |
| The event space (x 138 to 178) | **Passed** | A lap round its edge and across the middle, both bodies |
| The tree lines (z −934 and −1013) | **Passed, with jumps** | These aren't walks, as the trees stand in grates. Walked along anyway, the player jumps over the trunk colliders and gets through. The walks beside them (z −1018, −929) are clear |

**The gaps under 4 studs at ground level.** I measured them from the solid parts of every seat, table, planter,
tree, lamp, bin, bollard and the fountain. The tightest:
- 0.7 between chairs within one café set, too narrow to step into;
- 0.4 and 0.9 from the fountain's lamps to its coping and wall;
- 0.9 from a planter to its garden bench;
- 1.6 from a bench to a bin;
- 1.9 from a bollard to a bin;
- 2.5 from a fountain bench to a lamp;
- 2.4 and 2.8 inside and beside the café sets;
- 3.2 from a bin to the coping.

I walked into each one people could reach: bench/bin, planter/garden bench, bollard/bin, bin/coping, fountain
bench/lamp, a café set's chair corner. Every time the player stopped at the mouth or went in, then walked
straight back out, with both bodies. Nobody gets stuck.

**Seats:** there are none in the square, the same as the game's benches elsewhere, so this is by design.

## Finding 1: players can climb onto the fountain
- **What happens:** walking straight at the fountain on a phone, the auto-jump takes the player over the
  coping (3.1 high, 2.3 above the pavers) and up the tiers. They end on top of the sculpture, at y 18.
  - It happened both times, from the east.
  - Walking away brings them straight down and out.
  - The water isn't solid, so nobody is stuck in the basin.
- **Picture:** BSQ_fountain_top.
- **For World and Executive Development:** whether a player standing on the fountain matters. If it does, the
  fix is an invisible blocker over the basin.
- **Not checked:** whether Maplewood Park's fountain does the same. The dog-walk stop I used is beside that
  fountain, not at it, so that walk didn't settle it.

## Finding 2: the maples in the walks
This adds to World's known item: the town's StoreMaple has a solid TrunkCollider, an invisible slab 8 wide at
3.7 to 5.9 high, which is head height. The trunk itself isn't solid.

**The jumps:**
- The two maples in the sitting area stand in its middle aisle, at (62, −992) and (82, −992). Walking the aisle,
  a player's head meets the collider. On a phone the auto-jump lifts them onto it and over, up to y 11.8 to 14.7.
- The widest body sometimes stops against it instead (at x 56.1).
- Nobody is stuck. Every walk got through or walked back out.

**The camera:**
- Beside the sitting area's maple, the player's own camera is inside the leaves and the player can't be seen
  (picture BSQ_cam_sitting_maple, iPhone 17 Pro).
- This is the same as World's note about the leaves hanging to head height over the promenade, the south walk
  and the sitting area, and the same as QA's park finding.

**The decision is World's, Executive Development's and Julie's:** a tree with a clear trunk, or the maples off
the walks. The sitting area's two are the ones a player meets most.

## The shop's new inside (item 18): passed
- **What's inside now, at ground level:**
  - the white gondola as two runs, x −229.0 to −224.8;
  - the plain WallShelves on the east wall (x −218.7 to −216.7);
  - a produce stand by the back wall (x −235.5 to −231.5);
  - the two coolers, the counter and the bakery case.
- **Walked on the iPhone 7 with the usual body:**
  - the front door opened at the first tap;
  - then the front aisle, round the counter, behind it, the back aisle, both side aisles and the aisle between
    the gondola and the wall shelves;
  - all 15 steps were reached with no stall and no jump.
- **Picture:** MMW_ip7_white_shelves.
- **Not walked here:** the widest body, which World walked.

## Frame rate and console
**Frame rate:** fixed cameras in the same Play, on the iPhone 7, with shadows on. Studio was in the background, so
these numbers only compare the places with each other.

| View | fps (two 4 s readings) |
|---|---|
| Maplewood fountain (reference), before | 8.8, 8.7 |
| The boulevard's way in | 21.6, 20.8 |
| The middle, looking west | 21.7, 21.9 |
| The sitting area | 16.0, 17.7 |
| From Market Street's far sidewalk | 18.4, 18.2 |
| Maplewood fountain, after | 6.4, 6.5 |

The square reads two to three times the reference. Client memory was 4,125 MB.

**Console:**
- **No game errors.**
- **The shop's Plan line is gone,** now that its Plan attribute is 47 characters.
- **Studio's usual lines:** DataStore, TexturePack upload, rbxassetid 203785492 and the three rbxassethash lines.
- **One error was my own probe's,** not the game's.

## Not checked
- the phones upright;
- by bike;
- Answer taps, which were done at the park and the shop;
- whether Maplewood's fountain can be climbed too.

## Second look: the raised maples and the shop's touch-ups (QA, 2026-12-28, from 04:36)
This was one Play with no save. Studio held version 151 plus item 19a. Edit was the same after the Play: 510
scripts with the same sample sum, the square's 930 parts, the shop's 1,155, the park's 1,085, no QA_ or GP_
objects, and the simulator back on "default". The usual body was used, on the iPhone 17 Pro and then the iPhone 7.

**Finding 2 is fixed.** Each of the square's 20 maples has one upright collider fitted to its trunk, about 2
across.

**Walking into the trees:**
- I walked straight into both sitting-area maples, (62, −992) and (82, −992), from the west, east, south and
  north.
- All eight times, the player stopped at the trunk with no jump and no rise, then walked straight back out.

**The walks round them:**

| Walk | iPhone 17 Pro | iPhone 7 |
|---|---|---|
| The sitting area's aisle (z −992) | passed, no jump | passed, round both maples, no jump |
| The promenade (z −1016) | passed, no jump | passed, no jump |
| The south walk (z −932) | passed, no jump | not walked |

- Walked along the tree line itself (z −1013, not a walk), there was one jump on the spot, up to y 9.5, with
  nothing climbed.

**The camera:**
- **Sitting area:** beside the maple, the player's own camera has nothing between it and the player, on both
  phones.
  - On the 17 Pro, the player stands in full view under the clear trunk (BSQ_raised_sitting_maple).
  - On the iPhone 7, the bare lower branches cross in front of the player, who can still be seen through them
    (BSQ_raised_ip7_sitting).
- **Promenade:** the camera passed 0.3 from the box round the lowest leaves, and the branches showed across the
  top of the picture. The player was in clear view (BSQ_raised_promenade_2, 17 Pro).

**The shop's touch-ups: passed.** On the iPhone 7, usual body:
- the front door opened at the first tap;
- all 15 steps round the shop were reached with no stall and no jump: the front aisle, round and behind the
  counter, the back aisle, both side aisles, and the aisle between the gondola and the wall shelves;
- the gondola's green MAPLE MARKET end toward the door reads clearly (MMW_touchups_gondola_end_2);
- the widest body wasn't walked here; World walked it.

**Not checked:**
- the fountain's climb, finding 1, which is left as it is by Executive Development's call.

**Console:** no game errors. Only Studio's usual lines.
