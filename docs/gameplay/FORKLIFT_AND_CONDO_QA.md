# The forklift check and the condo extras (QA, 2026-12-27 to 2026-12-28)

QA's turn in Studio from 22:54 on 2026-12-27 until after midnight: one Play on the simulated iPhone 17 Pro
(sideways unless stated), plus the iPhone 7 and both phones upright for the condo. Nothing was saved or
published, and nothing was changed in Edit. Gameplay's 12 checks are the ones in
[FORKLIFT_QA.md](FORKLIFT_QA.md). The condo extras are the ones Executive Development added after item 12
([CONDO_VISIT_QA.md](CONDO_VISIT_QA.md)).

Everything below comes from probe output or pictures taken in this Play. Anything not seen says "not checked".

The test save: Level 14, certified at the end, cash $6,278, TotalXP 16,690, 2 stars. It owns a Cruiser
Bicycle (given with DevAction GiveItem) for check 11.

## The forklift: all 12 checks passed

| # | Check | Result | What was seen |
|---|---|---|---|
| 1 | Leave in the middle of stage 1 | **PASS** | Leave on the course's task line: toast "The stages you passed are kept". Standing (Humanoid state Running, no seat), the forklift gone, calls not paused (offDuty false). A tapped jump rose 6.9 studs, and walking to the counter worked. The card showed Start, with stages 1, 2 and 3 unticked |
| 2 | Leave in stage 2 with a pallet on the forks, by walking away | **PASS** | Stage 2 started after stage 1 passed. Picked up the Boxes at Dock 1 west. Tapped Get out, walked off the grounds to (−655, −727) and waited about 32 s. Toast "You left T&L Academy. The stages you passed are kept". The forklift and ForkliftWork were gone, and the save had Taught.ForkliftOperator = 1. The counter showed ✓, 2, 3 and Continue. Continue started "Stage 2 of 3": every pallet was back in place (Boxes (−688.4, −789.4), Drums (−683.6, −789.4), Crates on the rack) and the forklift was in the bay with nothing on the forks |
| 3 | Leave in stage 3 by closing the game | **PASS (the saved copy, as asked)** | Closing the game can't be done in Studio. During stage 3 the save had Taught.ForkliftOperator = 2 |
| 4 | Reset the character while driving | **PASS** | Health set to 0 while seated. Respawned at the studio home in 11.1 s, out of the seat. A tapped jump rose 6.0 studs, and walking worked. After 24 s the forklift was gone and the tracker hidden. Toast "You left T&L Academy. The stages you passed are kept". Taught stayed 2 |
| 5 | Finish it | **PASS** | Continued from stage 3: toast "You're a Certified Forklift Operator · +250 XP", once. XPIntoLevel +250, Certified.ForkliftOperator set, Taught cleared. Skills, Career tab: "📜 Certified Forklift Operator / Earned December 27, 2026 · T&L Academy". The whole course again ("Take it again", ✓✓✓): toast "Course finished again. Well driven". TotalXP 15,875 and cash $5,000 unchanged, and the certificate's date unchanged |
| 6 | Level 14, not certified | **PASS** | 30 asks to CallService's offers, 150 offers: no ProducePutAway, ProduceBringOut or JunctionCrossDock |
| 7 | Level 14, certified | **PASS** | Before any forklift job: 30 asks gave ProducePutAway 30, ProduceBringOut 30, JunctionCrossDock 0. After one ProducePutAway was finished: JunctionCrossDock 30 (and both Produce jobs 30) |
| 8 | Below Level 14 | **PASS** | At Level 1 the counter's card says "Opens at Level 14", with no Start. No forklift offers, and the message isn't sent |
| 9 | One job, from the answered call to the pay | **PASS** | Put the Delivery Away (Produce), answered by tap: cash 5,000 → 5,450 ($375 + $75 tip), XP +285. Junction Cross-Dock: 5,450 → 5,828 ($315 + $63 tip), XP +245. Also Bring Out: 5,828 → 6,278 ($375 + $75 tip), XP +285 |
| 10 | Leave a job half way | **PASS** | Put Away held at 1 of 4 with Greens on the forks. Task line, then Leave, opened "Abandon Assignment?". Tapped Abandon Job: toast "Assignment abandoned · −1 ★". The forklift and ForkliftWork were gone, and the player was standing at (−466.9, 3.8, −537.2). Cash and XP unchanged; the call ended NotFinished |
| 11 | The phone while driving | **PASS** | Opened by tap while driving (the Grind Line app showed the current job, "Put the Delivery Away · $375"), closed, and driving went on. Garage with the Cruiser Bicycle: "ⓘ Get out of the vehicle first"; Ride here and Retrieve greyed out. Tapping Ride here gave no bike, and the player stayed in the forklift seat |
| 12 | The testers' panel | **PASS** | Drive test, then "Put the Delivery Away (Produce)", put a forklift at Produce with the player beside it (console "[DriveTest] … forklift test ProducePutAway"). The robot finished all 8 legs in 215 s. Cash $6,278 and XP 16,690 unchanged, and no toast |

**Gameplay's extra, "Abandon Assignment?" while driving: PASS in both vehicles.**
- In the forklift, the question (HudQuestion, DisplayOrder 8) came up over ForkliftControls (order 6).
  Continue Working and Abandon Job were on top at their centres.
- In the Drive test Work pickup (in seat 1, with the South Green and Lake Path job on), the same question came
  up over DriveControls, with both buttons on top. I tapped Continue Working.

**Timings don't compare with Gameplay's.**
- Most of the driving was T&L's robot. For check 9, I moved the player straight to Produce.
- The robot took 220 s for Put Away (480 s from the answer) and 212 s for Junction (248 s from the answer).
- It passed stage 2 in 206–213 s and stage 3 in 115–116 s.

### Forklift findings
1. **T&L's robot can't pass stage 1 ("the controls").**
   - In 3 runs out of 3 it stalled against cone 2, at about (−682.1, −798.9) with heading −136 to −143.
   - It timed out at its 40 s limit but still printed "ok", even at 59 fps.
   - Stage 1 was driven with QA's own waypoint driver instead: stop in Box A, then reverse into Box B, then the
     lift.
   - This is T&L's to look at. The game's course itself passed.
2. **The run club banner covers the course card's Leave.**
   - The banner reads "🏃 Maplewood Running Club is gathering…" (Events.Banner, DisplayOrder 4, at 192,60, size 548×44).
   - It lay over Leave on the course card, and the first Leave tap failed. The second tap, after the banner had
     gone, worked.
3. **Testers only: while the Drive test forklift is out, calls ring but can't be answered.**
   - Each call ended Missed. Cause not found: Gameplay (2026-12-28) says nothing in Answer's code looks at the
     test forklift, and the same lost Answer happened once with no forklift out (condo extra 4). Whether the
     call screen closed at the tap or rang on wasn't recorded; QA records it at the next Studio turn.
   - Seen 3 times: once on the in-vehicle banner, twice by phone.
   - DevAction Cancel cleared it, and the next call was Accepted. The test forklift itself stayed out after
     Cancel.
4. **Testers only: in the Drive test pickup, the line "Go to the forklift and press Drive" stays on screen,
   across the open task card.**
5. **Testers only: in the Drive test panel, "Put the Delivery Away (Produce)" is below the visible list and
   needs a scroll.**
6. **The certificate shows on Skills' Career tab only, not on Overview or My Skills.** This may be intended.
7. **The task card folds by itself after 5 s (JobBar.LOOK).** This isn't a bug, but Leave has to be tapped
   within those 5 s.
8. **Testers only: inside a warehouse, the Drive test pickup says "No clear spot beside you: try somewhere more
   open".** Outside, it put the pickup on the open road.

## The condo extras (A2, Linden Court)

| Extra | Result | What was seen |
|---|---|---|
| 1. Upright iPhone 17 Pro and iPhone 7 | **PASS, with a finding** | Both phones, upright, inside A2 with a job on. The switch is at the top right: iPhone 7 192–362 × 124–168, 17 Pro 219–389 × 124–168, each 170×44. The rows are below it. Taps: 17 Pro → Urban Living, iPhone 7 → Natural Retreat; both took ("Look: …"). The switch covers the right end of the job bar (iPhone 7: the bar is 102–271, so 79 px of it; 17 Pro: 115–285, so 66 px). Tapping the bar's left part opened the task card. Quit (iPhone 7 235–292 × 183–206) sits below the switch and is on top: it opened "Abandon Assignment?" with both buttons on top, and I tapped Continue Working. The switch does lie over the card's title and its top right corner |
| 2. A call ringing while the switch's list is open (17 Pro sideways, no job) | **PASS** | The incoming-call screen (Ms. Tran, South Green and Lake Path, $250) came up over the left edge of the open list. Each row's centre and the switch stayed on top; only the rows' left edges were under the call screen. Urban Living tapped 13.8 s into the ring: it took. The call cleared by itself (Missed), about 15 s after it rang by my 1 s polling; Calls.RING_SECONDS is 12, the phone slid away, and the look stayed. Picture: CV_call_over_look |
| 3. A2's front door standing open with nobody near | **Explained** | Below |
| 4. A job running inside A2 on the iPhone 7 (sideways): Quit and Move on against the closed switch | **FAIL** | Below |

### 3. The front door
- **Before:** the door was closed. Its prompt read "Open", and the slab was solid (CanCollide true) at
  (−351.5, 16.6, −1003.7).
- **After tapping Open:** the prompt read "Close". The slab swung open on the tester's screen (it moved to
  (−353.4, 16.6, −1001.6) and was no longer solid).
- **The server's copy didn't move.** It stayed closed and solid, unmoved, at the same moment. So the door opens
  on the tester's own screen only.
  - Everyone else's screen copies the server, so they should see it closed.
  - That last part is inferred from the server's copy. A second client wasn't run.
  - The simulated non-tester in item 12 got no door prompt at all.
- **It stays open after the tester leaves.**
  - I walked out of the condo and down the street, 114 studs and then 147 studs away. Over about a minute it
    still read "Close" and wasn't solid.
  - It was still open on my return and when the Play ended.
- **Why, from HomeTestEntry:** the door closes only when "Close" is tapped, or when it streams out (and is
  closed before it comes back).
- **So the pictures were probably the tester's own screen.** Interior Design's "standing open with nobody
  near" (pictures 38 and 44) fits a tester's screen showing a door they opened earlier and never closed.
- **Possible fix (Residential/Interior Design to decide):** have the door close by itself once the tester is
  away, the way the visit ends.

### 4. A job inside A2 on the iPhone 7, sideways
- **Where things sit:**
  - the closed Look switch: 366–536 × 58–102;
  - the task card's Quit: 381–438 × 66–89, entirely under the switch;
  - Move on ("Finish job ✓", hidden until the job can finish): 227–376 × 66–89, so its right 10 px are under
    the switch too.
- **What is on top:** at Quit's centre the top object is HomeTestInside.Toggle (the switch).
- **The tap:** opening the card and tapping Quit opened the Look list. No "Abandon Assignment?" appeared.
- **Who it affects:** testers only, since only testers get the switch. On the iPhone 7 sideways, inside the
  condo, a job can't be left from the task card.
- **Upright it is fine.** Upright on both phones, Quit is below the switch (extra 1).
- **Answering the call:** on the iPhone 7 the call was answered by tapping Answer (send 373,245, the same as its
  centre). The first Answer tap didn't take and the call ended Missed. I couldn't find why: the tap was logged
  at Answer's centre and Answer was on top. The second ring's tap took.

### The rest of Executive Development's condo list
| Item | Result | What was seen |
|---|---|---|
| Out and back in | **PASS** | Walked out to 114 studs, then 147. The visit ended: the switch's screen was off and the blinds were back (21 of 21 showing). The switch's hidden text read "Loading Modern Comfort…", but the screen was off, so a player doesn't see it. Walked back in: "Look: Modern Comfort" was back 0.3 s after reaching the room |
| Nobody pushed out | **PASS** | Stood 5 s in the room after coming back in: moved 0.00 studs |
| fps, furnished against the shell, same spot and camera | **No difference measured** | Camera fixed at (−344.4, 18.8, −1007.6), the player in the living room, shadows on. Keep it plain: 17.8, 17.5, 17.4. Modern Comfort: 12.8 (the first reading, right after switching), then 17.5, 17.4. Urban Living: 19.2. Studio was in the background, so these aren't phone frame rates; they only compare the looks with each other. Client memory 1,976 MB |
| Office A's smooth paint boards | **PASS** | Office A, upstairs, Lakewalk, Costa: PaintColors is 13 parts, all SmoothPlastic. Picture CV_officeA_paintboards shows the "PAINT COLORS" board with White, Cream, Greige, Stone, Charcoal, Sage, Eucalyptus, Dusty, Navy, Terracotta, Caramel and Blush as smooth chips |
| Home buying still invisible | **PASS (as far as checked)** | No "for sale", "buy a home", "buy this home", "mortgage" or "homes to buy" text in any built screen. No buy-home or for-sale remotes or modules in ReplicatedStorage. The Home app itself wasn't opened this turn: not checked |
| The studio and a job after a visit | **Not rechecked** | Done in item 12. This turn a job (South Green and Lake Path) was accepted inside A2 and then cancelled with DevAction, not finished |
| One ordinary job | **Not rechecked this turn** | Item 12 finished Gateway Bike Lane Painting ($220, 165 XP, tip $44). This turn's finished jobs were the forklift ones (check 9) |
| The console | **No new game errors** | Below |

### Condo findings
1. **iPhone 7 sideways, testers only: the closed Look switch covers the task card's Quit, so a job can't be
   left inside the condo.** Upright is fine.
2. **Upright, testers only: the switch covers the right end of the job bar** (66–79 px) and the top right of
   the open task card.
3. **Testers only: the Drive test panel and the Look switch are both DisplayOrder 8.** With both open, the Look
   rows draw on top, but the Drive test list takes the taps. Seen upright on the 17 Pro: Urban Living did
   nothing until the Drive test panel was closed.
4. **The front door stays open on the tester's screen after they leave** (extra 3).
5. **The upright 17 Pro needs the tap 62 px lower** (send = position + (0, 62)), like the +(62, 20) sideways.
   This is only a tool note.

## The console
- **Known Studio lines:**
  - DataStore StudioAccessToApisNotAllowed;
  - TexturePack upload failed ×3;
  - an rbxassethash "not found";
  - rbxassetid 203785492 "Asset type does not match";
  - the Assistant's camera lines.
- **The Natural Retreat bed's texture:** rbxassetid 105541074659193 "No asset content representation found" ×3,
  the bed picture line already noted in item 12.
- **"[Dev] Can't ring … a call or job is on"**, when a ring was tried while a job was on.
- **QA's own lines:**
  - probe script errors;
  - the robot's errors after a real job had already ended (nil PrimaryPart or GetAttribute), which are
    harmless.
- **No new game errors seen.**

## After the Play
- **Play stopped.**
- **The simulator:** set back to "default", sideways, by script. It wasn't read back.
- **In Edit, these 16 scripts match the sums from the start:** Levels, ForkliftService, DriveTestController,
  ForkliftController, HudController, Interiors, InteriorLayout, InteriorDraw, InteriorController,
  HomeTestInside, HomeTestEntry, HomeTestService, the client and server init scripts, OfficePark and
  HomeService.
- **The rest of Edit:**
  - no QA_ or GP_ objects;
  - ServerStorage.InteriorProps holds 13 models;
  - InteriorDesignCandidates holds only "Replaced";
  - TL_CarCandidates is still there (not QA's);
  - Lighting.GlobalShadows is true.
- **One setting changed during the Play:** I turned shadows off on the client for a moment and put them back
  before the fps readings. That was Play only.
