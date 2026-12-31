# Level 15 switched on: QA's play-through (version 166)

*(QA, 2026-12-30 into 2026-12-31. Executive Development's brief: play the game with Level 15 switched on, the last big check before Julie is
asked to open it. Edit was version 166 as Julie published it. Nothing was saved or published.)*

## How it was switched on

Levels.LEVEL_15 and Boats.OPEN are read when the game loads, so they were set true in Edit for the seconds each Play needed to start, then set
back to false at once (Executive Development's yes, with its six conditions; Gameplay's four steps). Helper.OPEN stayed false, in Edit and in
every Play. There were three Plays, one for each device:

| Play | Device | Inside the Play | Edit straight after the start |
|---|---|---|---|
| 1 | computer (1411 × 701) | LEVEL_15 true, MAX_LEVEL 15, 6,500 XP from 14 to 15, Boats.OPEN true, Helper.OPEN false | Levels 6596/2143036722, Boats 8051/223592529 |
| 2 | iPad 10th generation (1179 × 819, touch) | LEVEL_15 true, MAX 15, Boats.OPEN true, Helper.OPEN false | Levels 6596/2143036722, Boats 8051/223592529 |
| 3 | iPhone 7, sideways (666 × 374) | LEVEL_15 true, Boats.OPEN true, Helper.OPEN false | Levels 6596/2143036722, Boats 8051/223592529 |

**Edit after the last Play:** 547 scripts; every script's sum, sorted by name, 1333325944 (as before the first Play); 72,510 parts in
Workspace; no QA_ or GP_ objects; LEVEL_15, Boats.OPEN and Helper.OPEN all false; Levels 6596/2143036722, Boats 8051/223592529; the device
simulator back to its default. No save at any point.

**The save:** a new Studio save each Play (API access is off), set to Level 14 with $4,200 by the testers' panel. In Play 1 it was given every
paid equipment kit, the Cruiser Bicycle, the Road Bike, the Front Cargo Basket and the Rear Rack and Panniers. **No car:** the testers' panel
can't give one, so nothing here was played by car.

## Blocks opening Level 15

**Nothing found.** Every job I took was finished and paid what it's approved to pay. No call offered anything that should still be waiting.

## Can wait

1. **The call card rounds a job's time down (Department 12, `PhoneController.jobTime`).** It shows whole minutes cut off, so Town Hall Care
   (231 s), Community Center Grounds (225 s) and the Big Neighborhood Walk (218 s) all read "⏱ 3 min". Each is nearer 4. This isn't Level 15's
   alone: it happens to every job over 2 minutes.
2. **The Community Center's side door can block the way back out (World).** In Lobby and Front Windows the guide takes the player out of the test
   room by the south wing's side door (`CommunityCenter.SouthWing.Building.SideWallB.Door`) and round to the front. Opened from inside, the
   door swings into the room and stands across the line the gold trail takes. My test player stuck there until it went round the door's end. A
   person can step round it. (The door's Open prompt shows from inside too, once the camera faces the door.)
3. **A ledge at Town Hall (World).** On the window step of Town Hall Care, my test player climbed out of the hedge bed onto a ground-floor window
   sill, 5.4 studs up, at about (−104.4, 8.4, −469.6). It couldn't get off by walking. A player can jump down.
4. **A tight spot at Junction Freight (World).** On the Fleet Wash Route, my test player got wedged between the gas-cage fence and the hub's
   plinth at about (−270, −861), near the 18-wheeler. The gold trail runs a few studs south of there.
5. **The Maplewood Professional card twice (Gameplay; testers only).** On the phone, after the testers' "ClearUnlocks", the Level 10 card came at
   Level 14. Once it was closed, it came again at Level 15, with only its own part. On the tablet the same steps gave the short Level 15 card.
   Only the testers' panel can clear a save's unlocks.

My own test player's slips aren't listed above. They were: missing Mr. Langford's 12-second calls twice (my tools answer a few seconds late),
leaving window patches, and stopping at the closed Community Center doors until it pressed E.

## What passed

### 6. Under Level 15 with the switch on (Play 1, Level 14)

- **Calls:** 12 jobs could call, none of them Level 15's, and no property stops.
- **The deck:** the Row prompt reads "Opens at Level 15 / Rowing".
- **An ordinary job:** Lawn Mowing for Mrs. Nguyen paid $90 ($75 + tip), 100%, as before.

### 1. Reaching Level 15

- **On the computer (Play 1).** At 6,455 of 6,500 XP, Leaf Blowing for Mr. Cooper paid $180 and brought Level 15. The HUD read "Level 15 · MAX".
  - The card, 380 × 260, listed no jobs: "LEVEL UP! / Level 15 / CLUBS AND EVENTS / 🚣 Rowing on Commons Lake / Take a boat from the deck at any
    time and row a course round the buoys. / Keep working to grow your name."
  - Continue closed it.
- **Ms. Tran's message.** When the message clock ran, her message came after the new save's own introductions: "Ms. Tran | Westbridge Commons |
  COMMUNITY · The row boats are out on Commons Lake! … every row earns rowing points. | 📍 Directions to the lake". It sat first in Messages.
- **On the tablet (Play 2).** The new save first showed the Maplewood Professional card, 400 × 654 and scrolling.
  - It covers everything up to Level 15, including "🚣 Rowing on Commons Lake" with the line above.
  - After that came the short Level 15 card, 380 × 206 and centred: "LEVEL UP! / Level 15 / Well done! / Keep working to grow your name." No jobs.
  - Continue closed both.
- **On the phone (Play 3).** The Maplewood Professional card fit the sideways iPhone 7 at 400 × 300, scrolling, with Continue in reach. Continue
  closed it. The short Level 15 card didn't come on the phone (see "Can wait", 5).

### 2. Whole properties

**Mr. Langford's first call** was the 3rd call at Level 15.
- The card read "INCOMING CALL · Mr. Langford · Fernway Property Care · Upstairs in his office · New calls wait while you're on your way · Not
  now / Visit him".
- His invitation stayed in Messages with "📍 Directions to Mr. Langford's office". The guide said 317 m.
- Walked by the gold trail: 117 s, upstairs to the desk.

**The talk at his desk.** "Talk | Mr. Langford" opened the card: "All nine front yards need mowing. Do three at a time if you like, there's no
rush. Willow Crescent: Yards 1 to 3 $315, 4 to 6 $250, 7 to 9 $280, All 3 stops $845". "Take it" started the nearest stop.

**Willow Crescent:**

| Stop | Paid | Done |
|---|---|---|
| Yards 7 to 9 | $336 ($280 + $56) | 100% |
| Yards 4 to 6 | $300 | 100% |
| Yards 1 to 3 | $378 | 100% |
| **All three** | **$1,014** ($845 + 20% on each) | the next stop started by itself each time |

- **"Carry on later"** during the travel: the job cleared, the property waited, and cash and stars didn't change. The Grind Line app's top
  showed "Willow Crescent, 3 stops left · $845 to earn", the stops, Give up and Carry on. Carry on started the stop again.
- **Leaving mid-stop:** at 29% I walked 140 studs away. The stop stayed open with its progress ("STOP 1 OF 3 | $280 | … 29%"), and I finished
  it on coming back.
- **Quitting:** Quit opened "Abandon Assignment?", and Abandon Job cost one star (3 to 2). There was no pay. Yards 7 to 9 stayed done, and $565
  was left to earn.
- **The testers' "Disconnect"** mid-stop: stars 2 to 2, the property waiting, $565 left.

**Mr. Collins's Maplewood yards** came as the 10th ordinary call after Willow Crescent: "Could you take all eight front yards? | 2 STOPS | $440
first | Oak Lane $440 | Birch Court $440 | $880 in all".
- Oak Lane paid $528 and Birch Court $528, both 100%: **$1,056**.
- His closing line came in Messages: "Eight yards in one go! You're not a kid with a mower any more."

**Linden Court Apartments** came as the 10th call after Mr. Collins: "3 STOPS | $315 first | Courtyard $315 | Flower beds $250 | Residents'
parking $220 | $785 in all".
- I missed the ring. His desk offered the same three stops.
- Flower beds paid $300 ($250 + $50), 100%.
- Then "Carry on later", and "Give up" in the app: "Give up Linden Court Apartments? It costs nothing, and the stop you finished stays paid."
  Stars and cash didn't change.

**Linden Court Townhomes** came as the 10th call after that: "Fourteen little gardens and one long lawn. … 2 STOPS | $405 in all". Taken at
his desk:
- the 14 front gardens paid $300 ($250 + $50), 100%;
- the long lawn paid $186 ($155 + $31), 100%;
- **$486** in all.
- His closing line: "The residents asked for your company's number. I told them it's just you!"

**After a property:** no card was still open, the property was gone from the app, and the desk was ready for the next.

### 3. The single Level 15 jobs

The six jobs that open at Level 15 are Town Hall Care, Bandstand Lawns, Lobby and Front Windows, Community Center Grounds, the Big
Neighborhood Walk and the Fleet Wash Route, six stops. Each was rung from the testers' panel, answered on the phone, played to the end along
the guide, and paid with its tip:

| Job | Caller | Paid | Done | On the way |
|---|---|---|---|---|
| Town Hall Care | Mrs. Bennett | $564 ($470 + $94) | 100% | the card counted "Wash all 20 windows · 8 of 20" |
| Bandstand Lawns | Ms. Tran | $450 ($375 + $75) | 100% | sweeping the raised bandstand floor |
| Lobby and Front Windows | Mr. Collins | $450 ($375 + $75) | 100% | the test room first, then the lobby; the card counted "Wash all 8 front windows · 2 of 8" |
| Community Center Grounds | Mr. Collins | $564 ($470 + $94) | 100% | seven steps |
| Big Neighborhood Walk | Mrs. Chen | $564 ($470 + $94) | 100% | "Collect the other dogs · stop 2 of 3", "Favorite places · 3 of 4", "Take the dogs home · stop 4 of 4" |
| Fleet Wash Route, six stops | Mr. Delgado | $450 ($375 + $75) | 100% | 18 steps, "Soap Junction's 18-wheeler" and the vans |

My walker's times aren't a person's, so none are given.

### 4. Rowing (Play 1)

- **The deck:** the prompt at the deck's end read "Row / Next: Two Laps". Pressed, the player was in the boat with "Two Laps / Buoy 1 of 17" and
  "W row · A D steer · S back · right mouse button look round".
- **Buoys:** buoys 1 and 2 counted.
- **"Stop rowing" (F):** back on the deck with nothing gained or lost (Fitness XP 0 before and after, cash the same). The prompt then read
  "Row / Next: Buoy Weave".
- **The phone's Fitness page:**
  - "Rowing | Commons Lake · any time | Next course | Buoy Weave · about 1:20 | Reward · 2 rows left this hour | +140 Fitness XP · +35 XP";
  - "0 of 200 points | 0 rows | Row in Cedarbrook: 200 points, Level 21";
  - "Next medal | First Strokes · 0 of 1 | Directions";
  - "Rowing medals 0 of 5".

### 5. The call mix at Level 15

Thirty calls were logged after Willow Crescent.
- **Westbridge:** of the 26 ordinary calls, 24 were from Westbridge. That's 92%. The other two were Maplewood's: Mr. Alvarez's Four-Dog Walk and
  Mr. Davis's Four-Dog Walk.
- **Whole properties:** calls 10, 20 and 30 (Mr. Collins, Linden Court Apartments, Linden Court Townhomes). That's 1 in 10.
- **Nothing early:** a server check of everything that could call at Level 15 found 97 jobs, of which 0 should still be waiting and 0 were above
  Level 15. Six were Level 15's own, the six above.

## What I couldn't check

- **A whole row.** My tools press keys a few seconds late, so I couldn't steer the boat round the buoys. That leaves unchecked:
  - the first two rows of an hour paying XP and the third only points;
  - the First Strokes medal and medals 2 to 5;
  - Four Laps, the other courses rowed through, and the club boat;
  - rowing on a tablet.
- **The short Level 15 card on the phone.** The testers' steps gave the Maplewood Professional card instead (see "Can wait", 5).
- **The full card with the rowing line on the tablet:** I saw the line on the tablet only inside the Maplewood Professional card.
- **A real phone or tablet:** everything here is Studio's simulator.
- **Cars:** none to give, so nothing was driven.
- **Two players at once.**
- **The Club Plaza Care and Garden Party jobs:** Ms. Tran's Club Plaza Care rang as an ordinary call. I didn't take it.
- **Two climbs on the yards:** feet 5.0 on Willow Crescent at about (−230.6, −1200.9) and on Oak Lane at about (120.2, 68.8). Both are probably
  porch steps; I didn't look.
- **The console:** the last page of Play 1's output had no script errors, only Studio's own (data stores off, texture uploads). Earlier pages
  were cut off by the tool.
