# Walking Willow Crescent Park (QA, 2026-12-28)

QA's walk through the park World built (`Workspace.Westbridge.WillowCrescentPark`, the lighter planting),
following [NEW_PLACES_WALK_CHECKLIST.md](NEW_PLACES_WALK_CHECKLIST.md). It was one Play from 01:40, with no
save. Studio held version 148 plus item 15. Edit was the same after the Play: 505 scripts with the same sample
sum, the park's 1,085 parts, no QA_ or GP_ objects, and the simulator back on "default".

The player was moved by walking only (Humanoid MoveTo, with physics), never by being placed on a spot. Moving
from one test spot to the next was by teleport. Phones: the iPhone 17 Pro sideways first, then the iPhone 7
sideways from the dog walks on. The body was the usual one (all scales 1, body type 0). World's walk used the
widest body, which is also the tallest (height 1.05, body type 1, proportion 1).

**Verdict: no blocker.** Everyone can get in, round and out. The ways round the park for the homes, the dog
walks and a job's guide are clear. Findings are below.

## Ways in, the walks and the crossings: passed
| What | Result | What was seen |
|---|---|---|
| South gate from Market Street's sidewalk | **Passed, round the sign** | The sign (Board 12 wide, Rail 12.6, between the piers) stands across the middle of the forecourt, so walking straight up the middle stops at the sign (z −1058.7). Round it on the west (x −397.5) and east (x −378.5) sides: 5 clear each side, walked with no stall. Then through the 5-wide ramp at x −388 and up the axis walk |
| The axis walk and the north walk | **Passed** | From the ramp to z −1244 at x −388 with no stall. The round bed at the north end has a 1.1-high edge, about 0.8 above the walk, and a walker steps up and across it |
| North crossing (−378, −1254) | **Passed** | Over the park-side kerb ramp, the zebra and the homes' kerb ramp to their sidewalk, and back. No stall, no jump |
| West walk and crossing (to 1 Willow Crescent) | **Passed** | The walk at z −1104 to its ramp, then the angled crossing from the kerb ramp at (−480.9, −1102.7) to (−499.6, −1095) and the homes' sidewalk, and back |
| East walk and crossing (to 9 Willow Crescent) | **Passed** | The walk at z −1150 to its ramp, then the crossing from (−270.5, −1150.3) to (−250.5, −1148), and back |

Pictures: PK_south_gate, PK_north_crossing, PK_ip7_west_crossing.

## The dog run: the gate can be jumped
- **The gate pad** at (−452, −1149) is clear in front of the gate. Between the bag station and the lamp there
  are 6.9 studs.
- **The pad from the loop:** walking from the loop to the gate passed.
- **Finding 1 (World, Gameplay).** The double gate and the railing are 4 high. A player's jump is 7.2 high,
  and on a phone walking into them auto-jumps:
  - walking at the closed gate from the pad took the player over it and into the run, at (−459.8, −1149);
  - walking at the railing elsewhere (z −1130) did the same.
  So "nobody goes in" doesn't hold: anyone walking into it on a phone is in.
- **Getting out:**
  - once in, walking at the gate jumped them back out;
  - at z −1130 the walk out stalled against the railing, and a tapped jump got them out.
  So nobody is trapped.
- **Possible fix (World, Gameplay):** a railing higher than a jump, about 7.5, or an invisible blocker over it,
  if keeping people out matters.
- **Between the bin and the railing** (a 1.6 gap): the walker hopped up and stood on the railing for a moment,
  then walked back out. Between the lamp and the railing it simply stopped and walked back out.

Picture: PK_dog_gate.

## Getting stuck: passed
- **The narrow gaps:** measured at ground level, from the solid parts of every bench, lamp, bin, table, sign,
  play piece and tree, five gaps are under 4 studs:
  - between the two lamps and the sign: 1.6, both sides;
  - PicnicTable2/PicnicTable3: 3.5;
  - the two spring riders: 3.6;
  - a bench and a spring rider: 3.6.
- **Walked into each:** the walker went into the middle, through to the far side and back out of all five with
  no stall.
- **Benches and railings:** walking into a bench or the railing auto-jumps the player onto or over it. This is
  phone behaviour, and the kit's maple collider does the same (World saw it too).

## The camera: one finding, not new
- **Finding 2 (World, for later).** Standing beside a maple, the default camera is inside its leaves and the
  player can't be seen (PK_camera_maple, by the west walk).
  - The kit's maple leaves hang down to 2.1 studs and spread 21.7 wide.
  - Its trunk collider is 3.2 to 5.4 high, which is what the auto-jump lands on.
  - It's the same tree as the 102 StoreMaples elsewhere, so not new. The park has 18 of them, several beside
    its walks.
  - A step away clears it.

## The ways round the park: passed
- **The dog walks round the crescent.** Pathfinding walked the whole Chen / Vasquez round with no stall: Chen's
  door at 1 Willow Crescent, then Market Street, the east side, the northeast bend, the north end, the northwest
  bend, Vasquez's door at 2 Willow Crescent, and back to Chen's. Each leg took 14 to 43 waypoints. Every stop
  stands on a sidewalk with nothing solid within 1.5 studs.
- **The homes.** From outside each of the 9 Willow Crescent homes' front doors, pathfinding reached Market
  Street (−400, −1050) with no stall (40 to 98 waypoints).
- **A job's guide.** Yard Care at 1 Willow Crescent, answered by tap. I followed its gold dots from Market
  Street, walking, and reached the job in 8 legs with no stall. It went to step 1, "Mow the front lawn".
- **By bike: not checked.**

## Frame rate
Three fixed cameras in the park and one at Maplewood Park's fountain, in the same Play, with shadows on.
Studio was in the background, so these numbers only compare the places with each other.

| View | fps (two 4 s readings) |
|---|---|
| Maplewood fountain (reference), before | 8.7, 8.9 |
| The way in, at the sign | 23.7, 23.0 |
| The middle | 29.7, 28.6 |
| Wide, from the east sidewalk | 22.7, 29.0 |
| Maplewood fountain, after | 8.6, 8.9 |

The park reads well above the reference. Client memory was 4,937 MB, a figure to compare at the next place,
not a finding. World's triangle readings are in captures/willow-crescent-park-2026-12-28/views.md.

## The console
- **No game errors.**
- **Studio lines:**
  - rbxassethash "Request asset was not found" for ce5735…, cdbfe80… and 0ebc998…. The first and the last
    weren't in the forklift Play's console.
  - "TexturePack property set failed to upload" about a dozen times, against 3 before. Probably the park's
    materials; it's a Studio upload line.
  - The usual DataStore lines and rbxassetid 203785492.

## Gameplay's Answer-tap test
A client hook recorded:
- when the call screen (or the driving strip) came up and when each tap arrived, so each tap's time into the
  ring is known to a hundredth;
- the screen and the call's status at the real +0.3 s and +1.0 s after each tap.

Taps came 7 to 12 s in, because of the tool's own delay.

| # | Where | Seconds in | Part of the movement | +0.3 s | +1.0 s |
|---|---|---|---|---|---|
| 1 | Phone, iPhone 7, on foot | 7.44 | wiggling | still up, ringing | Accepted |
| 2 | Phone | 9.81 | wiggling | still up, ringing | Accepted |
| 3 | Phone | 8.00 | shaking | still up, ringing | Accepted |
| 4 | Phone | 9.35 | still | still up, ringing | Accepted |
| 5 | Phone | 7.22 | wiggling | still up, ringing | Accepted |
| 7 | Phone | 11.84 | still | down, Missed | Missed |
| 9 | Strip, driving the Drive test pickup | 7.93 | still | still up, ringing | Accepted |
| 10 | Strip | 9.22 | still | still up, ringing | Accepted |

- **No Answer was lost.** Every tap on a moving button was accepted.
- **Tap 7 was late, not lost.** A call rings for 12 s (Calls.RING_SECONDS). The phone went down 12.2 s after it
  came up, so that tap came after the ring had ended.
- **Taps 6 and 8** were my taps elsewhere while a call was up, so they're left out.
- **A note on timing:** with taps this late, a ring that starts a moment before the screen shows leaves little
  time to answer.
- **Not checked:** the iPhone 17 Pro, and taps while the strip's Answer was wiggling.
- **The Drive test pickup didn't stop calls being answered** (taps 9 and 10).

## Not checked
- the iPhone 7 for every check (it took the dog walks, homes, the job and the taps; the 17 Pro took the walks
  and crossings);
- the tallest body again (World's widest is the same body);
- by bike.
