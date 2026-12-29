# Version 158, QA's second part (2026-12-28)

QA (department 09) played version 158 in Studio, plus World's flower stand fix (main 2f6267d), before Julie
publishes. Executive Development set the order. This was Play only: nothing was written in Edit and nothing
saved. The simulator's device and orientation were switched in Edit, which is accepted practice.

The tester used the widest body (height, width and depth 1, body type 0, proportion 0) and a Studio save at
Level 14. The cash, the Cruiser and its cargo were test values that vanished with the Play.

Everything below comes from probe output or captures in that Play. Anything not seen says "not checked".

## In short

- **Passed:** every job and walk that ED's list asked for, except deliveries' trail (not checked). The
  same goes for Department 12's items, except the parts named below. The iPhone 7 checks and the flower
  stand passed too.
- **Found:**
  1. The Travel Center's trail is drawn through a wall once (Gameplay).
  2. On a window job's squeegee step, "Finish job" shows at 4 of 10 windows (Gameplay / Department 12).
- **Known and finishable:** Lakeside's strip by the warehouse door needs one jump with the widest body.
- **Not reached:** the truck stop restrooms, the pickup leftover and deliveries' trail. Item 6's longest
  names, and the counts for dog walks, deliveries, putting boxes away and the forklift (item 7), weren't
  reached either.

## 1. Gameplay's turn 2

| Check | Result |
|---|---|
| Lakeside windows (LakesideSweep, Ms. Parker) | **Passed.** 45 floor pieces, then 10 windows, each with its own pin; 182/182, paid. |
| Lakeside's front windows from the warehouse door | **Finishable with one jump (known).** The trail runs between Warehouse/Wall (z −728.0) and TentYard/FencePanel (z −729.92): 1.92 wide, 1.80 at the FencePost (x −290). The widest body (3.56 wide) stops at x −297.9 walking and gets through with one jump. Studio's pathfinding finds no path at radius 1.8 and goes through at 1.5. |
| Travel Center windows (TravelCenterWindows, Mr. Dawson) | **Passed, with one finding (below).** 10 windows each pinned; 251/251, paid, twice. |
| The Copper Spoon (CopperSpoonSweep) | **Passed.** 50 floor pieces, then 11 windows washed and squeegeed; 170/170, paid. My walker got stuck at the kitchen pieces near (−462.8, −722.3) behind Shelving/Dispatch. Studio's own path round (via x −450) reached them, so this was my walker, not the game. |
| Junction (JunctionOfficeWindows, Mr. Hayes) | **Passed.** 14 windows; 182/182, paid. The low patch behind the bike rack, at (−230.4, 1.8, −800.2), clears when you push straight in. Played again on the iPhone 7 (part 3). |
| Maplewood sweep (FloorSweeping, Community Center) | **Passed.** 60/60, paid; the pin led to the last piece. On foot, the trail ran 130 studs (70 dots, nearest ≤ 3 studs) and ended at the closed front door, which E opens. |
| Maplewood litter (GroundsCleanup) | **Passed.** 12/12, a pin on each piece, paid. |
| Westbridge sweep | **Passed.** Lakeside and The Copper Spoon above, and SawyerStoreSweep: 90/90, paid. |
| Westbridge litter (HarvestLotCleanup) | **Passed.** 116/116, the pin led to the last piece, paid, no stuck spot. |
| The gold trail on foot | **Passed** on every job above: it led each time, and the only narrow place was Lakeside's strip. |
| The gold trail driving | **Passed.** In a test WorkPickup, driven by script about 400 studs down Maple Ave and the Boulevard from Main Street (60, 14): the trail kept 70 dots, the nearest 0.1–4.3 studs from the truck. It's a walking route along sidewalks, so my script, steering along it, ran onto the sidewalk near (−25, −294). That was my driving. |
| The gold trail on a dog walk (LakeDogWalk, Mrs. Bennett) | **Passed.** The pickup is inside Town Hall (its closed door opens with E). The trail stayed outdoors on LakePath, LakeWalk and the sidewalks, through her favourite places at (−42, −600), (−104, −537) and (−178, −600), then back by (62, −503) to Town Hall. Steps 1/3 to 3/3, paid, no stuck spot. |
| Deliveries' trail | **Not checked.** |

### Finding 1 (Gameplay): the Travel Center's trail through the wall

- **Where:** the squeegee step, standing on the 2-stud walk along the store's east wall (x 565.6, z −639).
- **What I saw:**
  - The trail to the next window on the south face (ring at 551, −656) was drawn straight through the
    store's east wall (Stone/Boards/Lining at x 564.7) and the back office (Safe, Cartons, Partition):
    three solid crossings.
  - It stayed that way after I moved 4 and 8 studs away and waited 8 s.
  - It redrew properly, with no crossings, only at (572, −662), by the SE corner.
  - Studio's pathfinding at radius 1.5 from that spot found no path either.
- **Effect:** it doesn't block anyone, because the pin is in sight round the corner, and the job finished
  (251/251, paid). It does point a player into a wall.

### Finding 2 (Gameplay / Department 12): "Finish job" at 4 of 10

On the Travel Center's squeegee step, the bar offered "Finish job" at "4 of 10". The patch count was at
85% or more while only 4 whole windows were done. At Junction, "Finish job" came at 11 of 14, which reads
as expected. The bar wasn't adjusted.

## 2. Department 12's turn 1

| Item | Result |
|---|---|
| 1. The bell: a tap in its middle, near its top and near its bottom each switches it once | **Passed** on the iPhone 17 Pro sideways (y 39, 49, 59), on the iPhone 7 sideways (y 19, 28, 37) and on the computer (y 166, 176, 187). Each of the three taps switched it once. |
| 2. A long pull from the bell puts the phone away without switching it; a short pull (about 20 px) springs back without switching it; a pull elsewhere on the top edge works as before | **Passed** on the iPhone 17 Pro, the iPhone 7 and the computer. The 20 px pull left both the bell and the phone as they were. The 150 px pull put the phone away (lowered to the peek on the computer) with the bell unchanged. The pull from the top edge's left end (17 Pro) put the phone away. |
| 3. The bigger phone and the upright phone: the bell and Close | **Passed.** The bigger phone (17 Pro sideways) has no bell: BellTap, the status bar and the RingSwitch are hidden. Its Close button puts the phone away. On the upright 17 Pro, the status bar's bell switched once from its top, middle and bottom, and Close put the phone away. |
| 4. A window job counts whole windows; the line fills smoothly | **Passed.** The card read "Step 1 of 2 · Wash the windows · 0 of 10 windows", and the bar went from "0 of 10 windows" to "9 of 10 windows" one window at a time. The line fill moved smoothly between counts (0.717 → 0.876). Junction on the iPhone 7: "0 of 14" to "13 of 14". |
| 5. A sweep and a litter job: a percentage, then "10 pieces left" to "1 piece left" | **Passed.** Litter (YardCleanup, Mr. Sawyer): the card said "Pick up the litter · 0%", the bar went 8% to 54%, then "10 pieces left" … "1 piece left", with "Finish job" from 3 left. Sweep (SawyerStoreSweep): 6% to 87%, then "10 pieces left" → "1 piece left", with "Finish job" from 86%. Nothing was cut off. |
| 6. At 85%: "Next step" with the count beside it, nothing cut off | **Passed.** Washing at 9 of 10, the bar read "9 of 10" beside "Next step" (and "13 of 14" at Junction). Not checked: the longest names ("17 of 20" or "10 left"). |
| 7. Quit on the card is never covered | **Passed on the phone and the computer.** My recorder never found Quit covered on the phones. On the computer, with the phone up and the Evening Social notice showing, Quit was the top element at its corners and its centre, clear of the phone (phone x 1164–1395; Quit x 778–862). Clicked, it opened "Abandon Assignment?", and Abandon worked. Not checked: dog walks, deliveries, putting boxes away and the forklift. |
| 9. An ordinary confirm sheet (Potted Fern, $25 cash) | **Passed** on the bigger phone and the usual phone (17 Pro sideways). "Confirm purchase", the fern's picture, Natural Retreat collection, Price $25, Your balance $2,478, After purchase $2,453, Cancel and Confirm. Every label fits. Cancel closed it both times and nothing was bought. I didn't compare it with version 154 side by side. |
| 11. A short greeting (Mrs. Henderson) | **Passed.** Upright 17 Pro: her greeting showed whole, to the closing quote, well clear of Decline and Answer. This greeting ran to 4 lines, not 3 or fewer. Sideways and on the iPhone 7, the call shows no greeting line, and the name, place, card and buttons all fit. |
| 12. "Preview in your home" on the bigger phone: one line, 4 seconds | **Passed.** The notice "Previewing in your studio for a minute: head home to see it" showed for 4.1 s on one line (TextBounds 397×17 at size 13). Roblox reports TextFits false because the text fills the label's whole width, but the capture shows it whole, ending "see it", inside its pill. |
| 13. Mr. Hayes's call (needs the Cruiser) | **Passed.** He rang only with the Cruiser plus both carriers: the round is 3 packages and the front basket holds 2. With the Cruiser, basket and rack (bought with test cash), his call showed "Motor Row Parcel Round · 3 packages", $190, 160 XP. Everything fits, sideways and upright on the iPhone 7. Declined by tap. |
| 13. A click on Decline on the computer while it rings | Passed in turn 7 (not repeated). |

Also seen: turning the phone while a call rings doesn't end it. A call stayed up through the turn and ended
at 12.5 s, the normal ring length.

## 3. The iPhone 7

| Check | Result |
|---|---|
| A window job, sideways then upright | **Passed.** JunctionOfficeWindows: Answer was tapped sideways and the job ran to "4 of 14 windows". I turned it upright and played on to 182/182 and the pay. "13 of 14" showed beside "Next step"; step 2's card read "Step 2 of 2 · Squeegee them dry · 0 of 14". Nothing was cut off and Quit wasn't covered. |
| A call, sideways and upright | **Passed.** Mr. Hayes sideways (answered by tap). Mrs. Henderson and Mr. Hayes upright (each declined by tap). Every label fits. The upright call view is whole once the phone has slid up. |
| The double doors, upright | **Passed.** At Maple Market Westbridge's front door, a tap on the one prompt opened both leaves together (−95° and +95°), and the button read Close. A second tap closed both, and the door has one prompt. My first two taps missed: I was too close, with the camera inside the doorway, so I put the camera behind the player. |

## 4. The flower stand (World)

The stand's Body is a MeshPart with CollisionFidelity Box. It sits at lx −8.22, lz 14.55 (footprint lx −8.80
to −7.63, lz 13.60 to 15.50), and the client sees the same.

| Check | Result |
|---|---|
| The widest body straight west into the stand at lz 14.2, 14.6, 15.0 and 15.3 | **Passed: solid.** The body stopped at lx −7.04, −7.03, −7.04 and −7.06, against the stand's face at −7.63, with no jump. That matches World's −7.03. At lz 14.6 the counter didn't stop it any earlier. Client rays at three heights on all four lanes stop at lx −7.63. |
| Ms. Pham's side (west of the stand) to box place 9 and back | **Passed.** Pathfinding at radius 1.8 found a path both ways. The walk had no stall and no jump, and stayed about 2.9 studs from the stand's centre. |
| The aisle to box place 9 | **Passed.** No stall, no jump; it ended 0.05 from the spot. |
| The aisle to the door | **Passed.** With the door open (E), the walk had no stall and no jump, and ended outside. With the door closed, it stops at the door, as it should. |

A note for World, not a fault: with auto-jump on (the player's default), a walk straight into the stand hops
over it. The stand stands 3.2 above the floor, and the jump reaches a root height of about 8.4. The lane
checks above were done with auto-jump off, as a player who doesn't jump.

## Left for later

- The truck stop restrooms.
- The pickup leftover.
- Deliveries' trail.
- Item 6's longest names.
- Item 7's counts for dog walks, deliveries, putting boxes away and the forklift.

## Studio after the turn

Play stopped, so the probes went with it. Edit reads:

- 522 scripts, QA_/GP_ 0, no player humanoid.
- Levels 6596 / 2143036722 (LEVEL_15 = false).
- PhoneController 115665 / 1364876086.
- MapleMarketWestbridge 71139 / 1355598936, the stand's CollisionFidelity Box.
- Gameplay's nine:

  | Module | Sum |
  |---|---|
  | GuideRoute | 12509 / 437154003 |
  | NavigationController | 26777 / 1573176623 |
  | JobService | 239545 / 1558746149 |
  | PropertyService | 20479 / 392603047 |
  | Jobs | 155561 / 890346590 |
  | NPCs | 80224 / 1341350354 |
  | Windows | 22415 / 692310680 |
  | WorkRoute | 8579 / 1814669911 |
  | DevPanelController | 11196 / 85488251 |

- The simulator is back on the computer setting.
- Nothing was saved.
