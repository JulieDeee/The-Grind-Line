# Walking Maple Market Westbridge (QA, 2026-12-28)

QA's walk through the corner shop World built (`Workspace.Westbridge.MapleMarketWestbridge`), following
[NEW_PLACES_WALK_CHECKLIST.md](NEW_PLACES_WALK_CHECKLIST.md). It was one Play from 02:45, with no save. Studio
held version 149 plus items 16 and 17. Edit was the same after the Play: 508 scripts with the same sample sum,
the shop's 1,060 parts, the park's 1,085, no QA_ or GP_ objects, and the simulator back on "default".

The player was moved by walking only (Humanoid MoveTo, with physics); moving from one test spot to the next was
by teleport. Doors were opened by tapping their Open prompt, as a player would.

- Phones: the iPhone 17 Pro sideways for most of it, then the iPhone 7 sideways.
- Bodies: the usual one (all scales 1, body type 0) and the widest, which is also the tallest (height 1.05,
  width, depth, body type and proportion 1, 6.8 tall).

**Verdict: no blocker.** Every way in and out, the aisles and behind the counter pass with both bodies.

**Not in this Studio:** Interior Design's three fixes (main 1d685d4: the Travel Center till, GroceryShelf on the
east wall, the warmer ceiling). The east wall still has the plain WallShelves, so they need their own look once
they're in.

## Ways in and out: passed
| What | Result | What was seen |
|---|---|---|
| Market Street's sidewalk, the forecourt, the front door | **Passed** | The forecourt is level with the sidewalk (0.8). One tap on the left leaf's Open opened it on both phones, and the walk in went through with no stall |
| The porch from the crescent | **Passed** | From the crescent's east sidewalk along the path, through the porch railing's opening (5.2 between the columns), along the porch, then through the 4.9 between the produce stands and the shop's front, past the door to Market Street's sidewalk. Widest body, no stall, no jump |
| The side door and the side yard | **Passed, see finding 1** | Out the side door's right leaf (widest body), down the side yard at x −211.5, past the three bins (cedar screen at x −206.3) and the bike rack, to the sidewalk. No stall |

Pictures: MMW_street, MMW_porch_from_path (a natural call was ringing in both).

- **Finding 1 (World, small).** The side door's first tap on Open did nothing. The prompt was shown at that spot
  and the tap reached it, but the door stayed shut. The second tap, a little longer, opened it. The front door
  opened at the first tap on both phones.
- **Note, by design.** Doors close by themselves 12 s after opening (DoorService's AUTO_CLOSE). A player who
  stops in the doorway is safe: the door waits while someone stands where it swings. One of my walks reached the
  side door after it had already closed and had to open it again, which is normal.

## Inside: passed
**What's inside, at ground level:**
- two coolers on the back wall;
- two GroceryShelf gondolas in the middle;
- the plain WallShelves on the east wall;
- the counter by the west wall;
- the bakery case in the back-west corner.

**The loop:** the front aisle, round the counter's front end, behind the counter, the back aisle, both side aisles
and the middle aisle. Every step was reached with both bodies, with no stall and no jump.

**The three narrow corners** are 1.2 to 1.3 wide:
- cooler / east wall;
- bakery / west wall;
- wall shelves / front wall.

The widest body was walked into each one. It stopped at the mouth (it doesn't fit), then walked straight back out.
Nobody gets stuck.

**Camera:** behind the counter and in the back corner by the side door, the player's own camera keeps the player in
view (12.4 from the head, over the counter or the shelves). Pictures: MMW_cam_behind_counter, MMW_cam_side_door,
MMW_ip7_inside.

## Outside: passed
- **The porch benches** can't be sat on. It's the same with all 76 benches in the game, so it's by design, not a
  finding.
- **The bed's fade** (9 clumps, tag FarPlantOpen), read by the camera's distance:
  - all whole at 88 studs;
  - mixed at 118, each clump going by its own distance;
  - all gone at 148.

  So it fades from the park as planned.

## Jobs, frame rate, console
**Jobs:** nothing in src points at the shop yet: no job, dog walk or customer. So there's no guide to follow there.

**Frame rate:** fixed cameras in the same Play, with shadows on. Studio was in the background, so these numbers only
compare the places with each other.

| View | fps (two 4 s readings) |
|---|---|
| Maplewood fountain (reference), before | 8.4, 7.3 |
| Market Street in front of the shop | 28.1, 28.6 |
| Inside, from the door | 37.5, 34.3 |
| The crescent's east mouth, looking at the shop | 19.0, 18.5 |
| Maplewood fountain, after | 7.6, 8.2 |

Client memory: 4,858 MB, against 4,937 in the park's Play.

**Console:**
- **Finding 2 (World, small).** "Removed invalid attribute 'Plan' from instance MapleMarketWestbridge". The shop's
  Plan attribute is the path `docs/world/westbridge/44-maple-market-westbridge.svg`, 52 characters, over Roblox's
  50. Nothing in src or the build tools reads it from the shop. The model keeps its Address, but the Plan label is
  lost in a Play and in the live game. A shorter path, or the file name alone, would keep it.
- **No game errors.** The rest are the usual Studio lines: DataStore, TexturePack upload, rbxassetid 203785492,
  and the three rbxassethash lines seen in the park's Play. One error came from my own probe (a Studio API name);
  it isn't the game's.

## Gameplay's Answer-tap test, the iPhone 17 Pro
The same client hook as in [WILLOW_PARK_WALK_QA.md](WILLOW_PARK_WALK_QA.md). Calls were rung again with DevAction
(Threads Delivery), and the phone's Answer was tapped on foot.

| # | Seconds in | Part of the movement | +0.3 s | +1.0 s |
|---|---|---|---|---|
| 1 | 8.93 | still | screen down, still ringing on the server | Accepted |
| 2 | 8.41 | wiggling | screen down, still ringing | Accepted |
| 3 | 6.91 | still | screen down, still ringing | Accepted |

- **None was lost.**
- **Unlike the iPhone 7**, the 17 Pro's call screen had already closed by +0.3 s, so the screen answers at once and
  the server follows within the second.
- **Not checked:** taps on the 17 Pro's driving strip.

## Not checked
- the phones upright;
- by bike.
