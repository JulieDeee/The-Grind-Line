# Version 144 plus the retake: QA's play (2026-12-27, evening)

Executive Development's item 8: play what players will get in this version. Studio was version 144
(the safety save) plus Interior Design's retake, in Edit, not saved. One Play, 18:00 to about 19:20.
No save, nothing changed in Edit. Everything below is from this Play's probe output, taps and
pictures; anything not seen says "not checked".

**At the start (Edit):**
- Every module in "Next save" items 1 to 7 matched main:
  - Department 12's four Buy button modules and the two run club notice modules, by their FNV sums;
  - the rest by Gameplay's sum (h*31).
- `WestbridgeKit.OfficePark` is 122440 / 929751206 by h*31. That's main b4a0614's file. The notes'
  "1023341000" is a different sum, not a different file.
- `DOG_WALKS` true, `FORKLIFTS` false, 13 models in `ServerStorage.InteriorProps`.
- One leftover that isn't QA's: `ServerStorage.TL_CarCandidates` (there at the start and at the
  end; QA left it alone).

**The test save:** a new Studio save each Play (API access is off). Level 14, 44 stars, $8,000 cash
given with the testers' tools. No Robux item was tapped.

## 1. The Buy button on phones: PASS

Every purchase below was made by real taps on the simulator.

**iPhone 17 Pro, sideways (viewport 750 × 381).** On every page, the button sits in its own bar
(gui y 253–284), above the white home bar (y 288–305).

| What | Taps | Result |
|---|---|---|
| A tool: Pro Gardening Kit, $150 | Shopping, Equipment, the kit, Buy, Confirm | bought, $8,000 → $7,850; "In use on every job it fits" |
| Clothing: Classic T-Shirt, $35 | Clothing, the shirt, Buy, Confirm | bought, $7,850 → $7,815; Wear and Open Wardrobe offered |
| A cash wallpaper: Skate Park, $300 | Phone Studio, scroll, Skate Park, Buy | bought and in use, $7,815 → $7,515 (no confirm sheet) |
| A cash icon pack: Coastal Escape, $300 | Icon packs, scroll, Coastal Escape, Buy | bought, $7,515 → $7,215; "Use this icon pack" offered |
| The white home bar | tapped from the icon pack page | home screen, with the new wallpaper and icons |

**iPhone 7, sideways (viewport 666 × 374).** The button is at y 248–278, the home bar at
y 282–299.

| What | Result |
|---|---|
| Clothing: Sunglasses, $30 | bought by tap, $7,215 → $7,185; "Wear it now" by tap put them on (Threads_Face on the body); the button then reads "Take off" |
| A tool: Car Detailing Kit, $200 | bought by tap, $7,185 → $6,985; it's the equipped car-care tool |
| A cash wallpaper: Paint Splash, $300 | bought by tap, $6,985 → $6,685, in use |
| A cash icon pack: Botanical Bliss, $300 | bought by tap, $6,685 → $6,385 |
| The home bar | by tap: the home screen, with Shopping, Inventory, Home, Community, Messages, Garage, Skills, and Grind Line, Wallet, Maps, Contacts in the dock |

**Computer view:** the Wide-Deck Mower's page shows "Buy for $250" inside the page (Body.Card).
There's no ActionBar, as before. Not bought.

## 2. The run club notice: PASS (iPhone 17 Pro sideways), with one note

**Placement, sideways on the iPhone 17 Pro.** The banner runs x 192–619 (gui) in every state:
gathering, running, complete, left, time's up. The Level pill ends at x 184 and the testers' Drive
test and Test saves start at x 628. Nothing overlaps. The progress bar sits under it at y 110.

**It waits while the phone is open:**
- A real Westbridge Running Club reminder ("starts in 0:56") showed on the computer view.
- On the iPhone 17 Pro with the phone open, it wasn't shown. After the phone closed it didn't come
  back, about 40 s later: by then its showing time had run out, it seems. Not checked further.
- **During a run:** the phone was opened at 14%. The banner hid under it, and came back after the
  phone closed (35%, "next: the deck · 0:56 left").

**Runs:**

| Run | How | Result |
|---|---|---|
| The real 18:30 Westbridge run (route 5, Town Hall and the Lake) | gathered at the arch ("✅ You're in! … Stay in the circle"), ran by script | **Time's up at 84%**: "you're out of the Westbridge Running Club. No penalty." **The cause is QA's, not the game's.** Studio was drawing 8 frames a second, so game time ran at 0.37 of wall time, while the run's clock is wall time. |
| A second try, the testers' Start event, the same route | the same | Time's up at 82%, for the same reason |
| **A whole run to the end** (testers' Start event, route 5, with the camera turned to the sky: 60 fps, game time 1.0) | gathered, then 26 checkpoints | **Finished in 45.9 s:** "🏅 Westbridge Running Club complete! +80 Fitness XP · +19 XP", then the "Run complete! 🎉 … Your first group run · 211 m" card. "Nice run!" closed it by tap. Stats: completed 1, distance 754. |
| **A run left halfway** (testers' Start event, route 2, The Commons Loop) | ran to 46%, then **Leave by tap** | "You left · you're out of the Westbridge Running Club. No penalty." Shown about 5 s. The stats didn't change (completed 1, distance 754). |

A real Evening Social notice ("gathering at the park gazebo") also showed while I was in the studio,
clear of the pills.

Not checked: the notice on the iPhone 7, and a real phone.

## 3. Gameplay's home fix: PASS

- **Start in the studio:** the Play opened in the studio (Studio1A).
- **Furniture:** the Modern Comfort Floor Lamp was bought by tap ($60, $6,385 → $6,325). It was
  placed with the HomeAction call (the Home app's own call, not by tap) in the FloorLamp spot. It
  shows in the studio (picture).
- **Leave and come back:**
  - walked out to the building's front door: the lamp stayed;
  - out on the street, then over in Westbridge by the arch: still in Workspace.MyHome;
  - back in the studio: the same place (−87, 6, −44.5);
  - the server's layout unchanged: `{current: Studio1A, spots: {FloorLamp: ModernComfortFloorLamp}}`.
- **A save with an unknown home id** (set by a Play-only server probe to `QA_UnknownCondo`, with a
  sofa in that home's layout):
  - the player's view (snapshot and GetHome) is the studio, with its lamp;
  - the save still says `QA_UnknownCondo`, and that home's sofa layout is kept;
  - Clear and Place in the studio both worked while it was set (the lamp went and came back on
    screen), and the save still said `QA_UnknownCondo` with its sofa;
  - put back to Studio1A afterwards.
- Not checked: coming back in a new session (each Studio Play is a new save), and a save with no
  home at all.

## 4. Lakewalk Realty's office (office A): PASS for walking; its own jobs: none to play

**Bodies (applied in the Play):**
- tallest: height 1.05, Rthro, proportion 1, width and depth 1; hip 2.78, head about 6.66 high;
- widest: height 1.05, width 1, depth 1, classic shape; hip 2.11;
- the player's own body put back after.

**The route, with each body:**
- in by the front door (south, z −854.8);
- to the stair foot, up the stairs to the upper hall, to the stair head;
- **office 2 (Mr. Lockwood)** and **office 3 (Ms. Costa)**: in through the door, then right round
  each desk: visitors' side, front left, left side, behind the desk past the sitter's chair, back
  right, right side;
- out again, back down the stairs and out of the front door.

**Results:**
- Every point was reached, with no stalls. Tallest body: 20 points in the offices. Widest body: the
  same 20, plus the stairs both ways.
- The widest body's first trip down the stairs was slow (10.6 s, 4 stalls). A second trip down took
  5.4 s with none. It didn't happen again; cause not found.
- Pathfinding wouldn't plan a route through the offices' doors for an agent this size (the
  doorway is about 3.9 wide). Walking straight in, as a player does, worked every time.
- Not checked: the small body; sitting in the chairs (nothing in the game seats a player there).

**Office A's own jobs:** I found none to play.
- No job in src names the office park (OfficePark, Lakewalk, Fernway or office A).
- `Workspace.Westbridge.Business.OfficePark` has no ProximityPrompt, job station or job attribute.
- So nothing there can finish or fail in this version. **For Executive Development:** if a job was
  meant, say which.

## 5. The forklift on the player's side, with no test started: PASS

Searched with the Drive test never opened in this Play.
- **Workspace:** 11 models named Forklift. All are the warehouses' and the Academy's parked props,
  with `Operational = false`, no seat, no ProximityPrompt and no MeshPart (the old block models).
  The rest are signs ("FORKLIFT PARKING", "FORKLIFTS ONLY" and others) and the Academy's classroom
  and course board. No yellow forklift, no working or test forklift, no course objects beyond the
  Academy's cones.
- **ReplicatedStorage:** the code is there but draws nothing: `Shared.Config.Forklifts`,
  `Shared.Util.ForkliftDrive`, `ForkliftWork`, `ForkliftTasks`, and the `ForkliftUpdate` and
  `ForkliftAction` remotes. Also the Paint Sprayer's meshes in PropMeshes, which is on sale at
  Level 14.
- **PlayerGui:**
  - "Forklift (Level 14, not open yet)" is in the testers' Drive test panel. DriveTestController
    builds that panel only when the server sends `DriveTestUpdate`. The Studio player is the owner,
    so it's built here. Not shown to be built for an ordinary player: not checked with a
    non-tester.
  - The Level 14 card lists the Paint Sprayer.

## 6. Nothing of home buying or the condo shows: PASS

- **Condos A2 and A3** (Linden Court Apartments A): each has the same five parts (Balcony, Floors,
  Lights, Partitions, Shell) as A4 and A5, with 180 parts and no MeshPart. Nothing is drawn inside.
  No `Workspace.Interiors`.
- None of the 13 InteriorProps names is anywhere on the client. The 8 "PendantShade" hits are the
  Travel Center shop's old plain Parts.
- **InteriorProps:** no copy on the client. The client sees nothing in ServerStorage.
- **Find a Home:**
  - the phone's apps and dock have no Find a Home;
  - nothing in PlayerGui says find a home, for sale, Lockwood, realtor, condo or mortgage;
  - the Home app's Properties tab shows only "Your studio" and the existing "More homes: New places
    to live will be listed here in a future update."
- **Mr. Lockwood's call:** there's no Lockwood in Config/NPCs or anywhere in src's code, so no call
  can come from him at any level. The calls offered at Level 14 (CallService.offersFor) name none.
  Other levels' offers: not listed (no NPC to offer).
- `HOMES_FOR_SALE` isn't in this version's Levels.

## 7. Ordinary jobs, one dog walk, the console

Played by script, each called with the testers' RingJob and answered. Pay is the config's.

| Job | Result |
|---|---|
| **Willow Yard Fence One** (Mr. Chen) | **Pass.** 261.9 s, all 6 steps, $315 + 225 XP (the config's), tip $63, quality 100 |
| **Neighborhood Dog Walk** (Mr. Chen) | **Pass.** 175.3 s, all 3 stops, $345 + 245 XP, tip $69, quality 100 |
| **Gateway Bike Lane Painting** (Mr. Bennett) | **Pass.** 149.8 s, $220 + 165 XP, tip $44, quality 100 |
| Town Hall Lawn (Mr. Bennett) | **Not finished by my driver**: 300 of 740 cells in 298 s, then cancelled. My walker isn't built for mowing. Not a game fault shown. |
| Town Hall Inside (Mr. Bennett) | **Not finished by my driver.** Step 1 (dusting) done, 122 of 123. Step 2 is the front windows, washed from outside, and my walker can't open the building's closed doors to get round. (The back door opens by its Open prompt, tapped by me once.) Cancelled at 0 of 36. Not a game fault shown. |

**Console:** no new game errors. Only the known Studio lines: DataStore "StudioAccessToApisNotAllowed",
"TexturePack property set failed to upload", "rbxassethash … Request asset was not found" (3 hashes),
"rbxassetid://203785492 … Asset type does not match".

Mine:
- "Items:13" and "Jobs:51" (my unparented module copies);
- "GetPivot is not a valid member of Folder Workspace.MyHome";
- one "[Dev] … Can't ring TownHallInside: a call or job is on";
- "Several joints in '<player>' move a part named 'Head'" (twice, after I changed the body for
  item 4);
- the Assistant's "changed camera type" lines.

## Left as found

- Play stopped and the simulator back on the computer view ("default").
- Every module listed above has the same length and sum after as before.
- 13 models in InteriorProps, one GrindLineKit, HttpEnabled false, ClockTime 15.6,
  StreamingMinRadius 3000, no Workspace.Interiors.
- No QA_ or GP_ object; only `ServerStorage.TL_CarCandidates`, which was there before.
- Nothing saved.
