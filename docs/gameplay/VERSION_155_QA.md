# Version 155, turn 5: QA (2026-12-28)

This turn checked the four "For QA (version 155)" lists in the queue file: Gameplay's (turn 4),
Department 12's, World's and Interior Design's. It was one Play in Studio, with nothing saved and nothing
published. Everything below is from probe output or pictures taken in this Play. Where it says "not
checked", I have no output for it.

The phones are Studio's simulator, not real phones. The simulator was switched by script in Edit and put
back on "default" at the end.

## Before and after (Edit)

At the start and again after the Play, every module matched the four turns' notes (length / h*31):

| Module | Sum |
|---|---|
| PhoneController | 105584 / 1984366688 |
| Interiors | 24109 / 1398360209 |
| InteriorLayout | 45733 / 1777955993 |
| DoorService | 8276 / 1242475943 |
| DoorPairs | 2057 / 526959821 |
| Jobs | 154844 / 1848294467 |
| Leaves | 25555 / 1694758908 |
| DogWalks | 25581 / 2024759634 |
| Levels | 6596 / 2143036722 |
| JobService | 234096 / 599208931 |
| BalconyDoor | 5074 / 312861500 |
| HomeTestEntry | 18518 / 584414679 |
| HomeTestInside | 11653 / 1205845367 |
| TownHall (kit) | 29556 / 1173004305 |

Both times there were 516 scripts, nothing named QA_ or GP_, and `Levels.LEVEL_15 = false`. My probes
were all inside the Play and ended with it. In the Play only, the character was given the widest body
(width 1, depth 1, height 1.05, body type 1) for the walk-throughs.

## What needs a decision

1. **The dealers' doors swing opposite ways** (Gameplay). Economy Motors and Premier Automotive have
   double doors, and both leaves at each dealer carry OpenAngle 95 with the same hinge orientation. So one
   leaf swings in and the other swings out. When Premier's doors were open, leaf 1's slab was at z −552.2
   and leaf 2's at z −554.4. Maple Market's leaves are −95 and +95, so they both open to the same side.
   The attribute is on the map and predates this change, but it shows more now that both leaves open
   together. The fix would be OpenAngle −95 on one leaf at each dealer. Picture:
   V155_premier_leaves_opposite (the phone covers part of it).
2. **The records shelves' boxes float** (World 2). Each shelf has only a back panel and boxes; there are
   no boards. The boxes stand in four rows (bottoms at y 3.0, 4.9, 6.8 and 8.7), so the top three rows
   stand on air. The builder (`shelves` in tools/westbridge-build/TownHall.luau) has always made them this
   way, at the front shelf as well as the back. This turn didn't cause it, but it fails "nothing floats".
   Picture: V155_world_shelf1.

## Gameplay

**1. The four double doors: pass where checked.** Both leaves opened and shut together every time, and
Close closed both. Each door has one prompt, on a part "DoubleDoorPrompt" in the middle, and none of the
eight leaves has a prompt of its own.

| Door | Computer (E) | iPhone 7 sideways | iPhone 17 Pro sideways |
|---|---|---|---|
| Maple Market front | 12 of 12 | not checked | 10 of 10 (6 outside, 4 inside) |
| Maple Market side | every press within 8 studs | 20 of 20 straight on, slants 4 of 4 | 4 of 4 |
| Economy Motors | 12 of 12 | not checked | 4 of 4 |
| Premier Automotive | 12 of 12 | not checked | 4 of 4 |

- On the computer, the 6 spots at each door were straight on, two slants and both sides.
- On the 17 Pro, the side door's Open turned both hinges from 90° to −175° and −5°, and Close brought both
  back to 90°.
- Not checked: any door with the phone upright, and the other three doors on the iPhone 7.

**2. The side door's first tap.**
- Standing on the iPhone 7 sideways: 20 of 20 first taps (10 Open and 10 Close), plus 1 of 1 along the
  wall on a recheck. Earlier, 2 taps along the wall were lost after the character had drifted 5 studs. I
  couldn't find out why it drifted.
- After turning the camera with a swipe: 3 of 4 one at a time, then 5 of 6 swiping away and back, and one
  more lost after a failed tool call. As a control, the Lakeside restroom's single door got 4 of 6 after
  the same swipes. So the taps lost after a swipe come from the simulator's touch or the tool, not the
  double door.
- The prompt's button reaches ±66 × ±35 px around its point. A tap 70 ms after the auto-close still worked.
- Walking up on the computer with D and pressing E: every press within 8 studs worked (opens at 7.4,
  4.7, 3.4 and 4.4 studs, and 3 closes). Presses at 9 to 12 studs did nothing, which is right.
- Walking while tapping on a phone needs two pointers, and the tool has one. So "walking up" on the phone
  was checked on the computer instead, as the list allows.

**3. Walking through: pass.**
- Side door: 6 of 6 with the usual body and 6 of 6 with the widest. Through the pockets beside both open
  leaves, in and out, nothing snagged, and the door stayed open while I was in a pocket.
- Widest body: Maple front 6 of 6, Economy 6 of 6, Premier 6 of 6. Economy and Premier each had to be
  reopened once, because the door shut itself at 12 s during a slow pass.
- One Economy walk ended 1.1 studs short of a point 6 studs outside. Nothing collidable was there.

**4. Standing in front of a leaf and opening it.** Opening pushes whoever is in the swing.

| Door | Leaf | Pushed |
|---|---|---|
| Side door | left | 0.95 studs outward |
| Side door | right | 0.93 studs outward |
| Maple front | the two leaves | 1.97 and 2.05 studs away |
| Economy | leaf A / leaf B | 1.09 / 0.00 |
| Premier | leaf A / leaf B | 0.95 / 0.00 |

- The 0.00 leaves are the ones that swing the other way (decision 1).
- At the side door, standing in a leaf's swing held it open for 16+ s. It closed 1.0 s after I left. The
  auto-close is 12.0 s otherwise.

**5. Single doors: pass on the computer, 14 of 14 with E.** These were 12 Oak Ln's front door, Main
Street's grocery, the Community Center, Economy Motors' manager's office, Premier's staff room, the truck
stop's back office and Town Hall's back door.
- The residents opened Main Street doors with no player near: the grocery 3 times and the clothing store
  once, each holding about 4 to 5 s.
- Not checked: the truck stop's restrooms during the restroom job, and single doors on the phones (other
  than the Lakeside control above).

**6. Town Hall Lawn: pass.**
- Mrs. Bennett's call said "Town Hall Lawn / $155 / 115 XP / 75 s / No gear". I answered on the iPhone 7
  sideways, and the card said $155.
- Mowed by walking: 722 of 740 cells (the minimum is 629), with 18 out of reach. Then I tapped Finish job
  on the bar.
- It paid $155 and 115 XP, with a $16 tip and quality 97.

**7. Level 15 stays shut: pass.**
- At Level 14, Club Plaza Care, Town Hall Care, Big Neighborhood Walk and the six-stop wash are all
  pending, unlock level 15. None rang by itself, and none is listed in Shopping or the items.
- Natural calls skip pending jobs (CallService). The testers' DEV "ring" tool can still ring them, which is
  how a tester tries them. They showed up only as my own declined calls.
- The level bar reads "Level 14 · MAX".

## Department 12 (phone)

**1. Long names: pass for Mr. Ortiz on both phones.** "Warehouse Sweep: Staging and Pickup Hall" sits on
two lines above the pay. The STANDARD tag is hidden for a two-line name, the whole address shows, and
nothing touches the buttons.
- On the 17 Pro sideways, the name is at 304–445 × 149–173 and the buttons at 312–354 and 395–437.
- On the iPhone 7 sideways, the buttons are at 272–312 and 353–393.
- Not checked: Mr. Hayes's Motor Row Parcel Round. The ring tool refused it because there was no Cruiser
  bicycle.

**2. A short call: pass.** Mrs. Henderson's Lawn Mowing is on one line, and the tag shows. The XP, time
and gear are inside the card. On both phones sideways, Decline gave Declined and Answer gave Accepted.
On the 17 Pro there are 41 px between the buttons.

**3. Upright, and changes while it rings: pass where checked.**
- Upright on the iPhone 7, the call is full-screen and fine.
- Turning the phone from sideways to upright while it rang: it kept ringing, with the right layout.
- "Bigger phone" while it rang switched to the wide layout and kept ringing. Decline worked there. The
  buttons are 16 px apart (463–548 and 564–649).
- Not checked: a call on the 17 Pro upright.

**4. Notices away from home.**
- "Preview in your home", at the normal phone size on the iPhone 7 sideways: **pass.** Two lines inside
  the phone (text 260–405, phone 237–429), on screen for 4.0 s, and the text fits.
- The same notice in the wide "Bigger phone" layout: one line across the wide phone, the whole text
  visible in the picture, but **on screen for 2.3 s, not 4**. TextFits reads false (397 px of text).
  Department 12 can say whether 2.3 s is meant for the wide layout.
- "Ringer on", from the bell: **pass.** One small line (44 px), 2.1 s.
- "Vibrate on: calls buzz instead of ringing": one line, 2.0 s. It shows whole in the picture, but TextFits
  reads false: the text is 144 px in a 144 px label.
- I tapped the bell on its lower edge, the spot Department 12 already found is the only one that works on
  the iPhone 7.
- Nothing was bought. One tap meant for Preview landed on the fixed "Buy for $25" bar while the list was
  still scrolling, and it opened Confirm purchase for the Potted Fern (cash, not Robux). I tapped Cancel.
  Cash stayed $50,171.

**5. Driving with a call ringing.**
- As the driver of the Work pickup, the call shows on the strip (Mrs. Henderson, $75 · Lawn Mowing).
  Decline on the strip gave Declined, and Answer gave Accepted. **Pass.**
- As a passenger in the parked pickup, a call opens the full phone instead of the strip.
- Getting out while it rang: the call moved from the strip to the full phone and was still ringing 5.5 s
  in. **Pass.** My tap after that landed at 15.5 s, after the ring had ended (Missed), so Answer or Decline
  after getting out wasn't proven.

**6. On a computer.**
- The long call (Mr. Ortiz): the name is on two lines (1196–1362 × 396–425) above the pay, the tag is
  hidden, the address fits, and the stats are inside the card. **Pass.** My Decline click came after the
  ring had ended, so a click on the computer wasn't proven.
- The long notice: two lines inside the phone (text 1192–1367, phone 1164–1395), 4.25 s, and the text
  fits. **Pass.**
- Seen in passing:
  - The customer's greeting above the card is cut off mid-sentence at its third line, with no "…"
    (picture V155_d12_pc_longcall).
  - Ms. Vasquez's "Sweep, Windows and East Lot" showed on two lines with the STANDARD tag beside it. On
    the phones, the tag hides for two-line names.

**Testers only.** On the iPhone 7 upright, the "DEV · tap to show" button covers the second line of a
long name ("Pickup Hall"). From item 21: it also overlaps Continue Working by 5 px, and the Test saves
panel starts at x −16.

## World (Town Hall's records room)

**1. Outside the back wall: pass, on the computer and the iPhone 7.** No box shows in the brick or the
glass of the three windows (pictures V155_world_backwall_out and V155_world_backwall_phone).
- The back shelf's panel is at z −505.0 to −504.5 and its boxes at −504.5 to −503.5. The glass is at
  −505.5.
- The front shelf's panel is at −471.5 to −471.0 and its boxes at −472.5 to −471.5. The glass is at
  −470.5.

**2. Inside: the boxes are on the room's side, but they float.**
- Both shelves carry their boxes on the room's side, flush against the panel (56 boxes at the back, 60 at
  the front).
- No box overlaps anything: plaster, corner, trim or glass. Only the panels touch the floor and a window
  trim.
- **Fail on "nothing floats"**: see decision 2.

**3. The sweep: pass.** The records room's floor belongs to Town Hall's ground-floor sweep, "Sweep,
Windows and Forecourt" (Level 13). Town Hall Care itself is the outdoor job.
- All 30 dust spots in the records room were reached and swept, from z −501.3 to −474.8 near the shelves.
  One took a second pass because my walker moved on too fast, not because it was out of reach.
- Walking straight into each shelf, the body stopped at the panel's face: z −503.81 at the back (the body
  reached −504.49) and −472.19 at the front. It went through the boxes at x −180.5, −172.5, −165 and −163.
  **The boxes don't stop the body; the panel does.**
- The whole floor step finished: 123 spots across the records room, the lobby and the municipal hall. Then
  the job moved on to the windows, and I cancelled it there.

**4. The rest of the hall: pass as far as walking shows.** Walking the lobby and the municipal hall for
the sweep, only walls, desks and the partition stopped the body (its door is at z −492 to −484).
- Not checked: comparing every part with version 154. I have no copy of 154 to compare against.

## Interior Design (A2 as a tester)

I went in through the "Open / Test entry" prompt at A2's front door, on the computer.

**1. The kitchen metal is silver: pass, on the computer and the iPhone 7.**
- Every metal piece reads SmoothPlastic 202, 201, 199, reflectance 0.05: 59 parts (handles, fridge,
  freezer, hob handle and knobs, sink bowl), plus the tap. Nothing in the kitchen is gold or chrome.
- The oven door and display are black (20, 20, 20), and the hood's filter is grey (96).
- Pictures: V155_id_kitchen_natural (computer) and V155_id_kitchen_phone.
- For Julie's eye, outside the kitchen: A2's own door hardware is a gold-coloured metal. That's the two
  room-door handles (190, 170, 120), the balcony door's two handles (190, 170, 120) and the front door's
  knob (214, 170, 72). They belong to the flat's shell, not the kitchen, and nobody asked me to check them.

**2. Each look draws: pass.**
- Keep it plain draws 314 interior parts. Modern Comfort, Urban Living and Natural Retreat draw 334 each.
- The kitchen is the same silver in all four.
- The console shows no new warning. Its only errors were my own two probes (a copied Jobs module, and a
  wrong device call).
- I put the look back to Modern Comfort.
- **On the computer, the open phone covers the bottom of the looks list**, so Natural Retreat can't be
  clicked until the phone is put away (P).

**3. An ordinary player sees none of it: not repeated this turn.** Item 21 checked it with players who
aren't testers (docs/gameplay/CONDO_A2_LOOK_SWITCH_AND_BALCONY_QA.md). HomeTestEntry and HomeTestInside
have the same sums now as then.

## Not checked, in one place

- The double doors with the phone upright, and three of them on the iPhone 7.
- The truck stop's restrooms during the restroom job, and single doors on the phones.
- Mr. Hayes's long call (no bicycle), and a call on the 17 Pro upright.
- Answer or Decline after getting out of the pickup, and a click on a computer call (both came too late).
- Town Hall compared part by part with version 154.
- An ordinary player in A2 this turn (item 21's check stands).
