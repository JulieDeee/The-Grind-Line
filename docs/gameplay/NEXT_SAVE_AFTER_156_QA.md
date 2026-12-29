# The save after 156, turn 7: QA (2026-12-28)

This turn checked the "For QA" lists of the save after version 156: Department 12's certificate turn and
turn 1, World's turn 3 and short slot, Interior Design's condo A2, Executive Development's dealers' doors
and Gameplay's turn 2. It took three Plays in Studio. Nothing was saved or published, and nothing was
bought. Everything below comes from probe output or pictures taken in those Plays. Where it says "not
checked", I have no output for it.

The phones are Studio's simulator, not real phones: the iPhone 17 Pro, sideways (749 × 381) and upright
(400 × 777). The computer is Studio's "default" (1411 × 701). The simulator was switched by script in Edit
and is back on "default" (ScaleToPhysicalSize) at the end.

## Before and after (Edit)

- **At the start:** 38 of 38 module sums matched the turns' notes (length / h*31). These were Department
  12's turn 1 (ten), Gameplay's turn 2 (nine), World's (five), Interior Design's (three) and the
  certificate's (ten), plus Levels 6596 / 2143036722. The two dealer kits matched too (adler):
  EconomyMotors 71262 / 147001418 and PremierAutomotive 63773 / 430593390.
- **At the end:** I re-checked only Levels (6596 / 2143036722, `LEVEL_15 = false`) and PhoneController
  (115665 / 1364876086, Studio's own, never main's). I wrote nothing in Edit except the simulator device.
- **Both times:** 522 scripts in the code services, nothing named QA_ or GP_, no humanoid in Workspace and
  no Workspace.Interiors.
- **Probes:** all of them ran inside the Plays and ended with them. In the first Play only, the character
  was given the widest body (height, width and depth 1, body type 0, proportion 0; box 3.58 × 6.91 × 2.01).

## What needs a decision

1. **The corner shop's flower stand can be walked through** (World). The widest body walked straight west
   into the stand and went through it at four heights along the stand (lz 14.2, 14.6, 15.0 and 15.3). It
   ended past it, at lx −10.0 to −11.0. It stopped only at lz 13.8, the stand's near end. Rays found the
   stand's body only at lz 14.5 and height 3.0. World's notes say it is solid, so nobody walks through it.
   - The walks the turn asked for all pass: Ms. Pham's side past the stand to box place 9 and back, the
     aisle to box place 9, and the aisle to the door.
   - The stand's Body MeshPart is at lx −8.22, lz 14.55 (footprint about lx −8.80..−7.63, lz
     13.60..15.50), CollisionFidelity Default. Picture 06.
2. **On the computer, the open phone covers the tester's Look panel** (Interior Design / Department 12).
   This is tester-only. With the phone up (after a call), the phone (x 1164–1395, from y 210) covers
   "Urban Living" and "Natural Retreat" in condo A2's Look panel (x 1113–1273, y 214–308). The phone draws
   on top (DisplayOrder 10 against the panel's 7). My click meant for Natural Retreat opened the phone's
   Wallet instead. With the phone put away (P), the same click worked. Picture 16.

## The forklift certificate (Department 12)

All of these were on the iPhone 17 Pro sideways unless it says otherwise.

| Check | Result |
|---|---|
| Pass the course's last stage for real | **Pass.** The save was at Level 14 with Taught 2. The counter's card showed stages 1–2 ticked and Continue. The seat was taken by a real E press, and Transportation & Logistics' robot drove "Academy: the trailer" (the seat was left after 123 s). TotalXP went 15,625 → 15,875 once. Certified was saved and Taught cleared. The certificate showed the date, "Certified Forklift Operator", Mrs. Ingram / T&L Academy, "+250 XP" and Continue (picture 01). |
| Close it from the seat's end, then the camera and the thumbstick | **Pass.** Close was a real tap, and Seen was saved. The camera came back Custom on the Humanoid. The thumbstick walked 24.9 studs on open floor and 35.4 studs from the set-down spot. A jump rose 7.2. A finger drag turned the camera 140° (picture 02). |
| Skills opens it | **Pass.** Career → "See your certificate" opened it over the phone, with Close and no XP line. Close left the phone on Career (pictures 03, 04). |
| The whole course a second time ("Take it again") | **Pass.** The card read "✓ Certified Forklift Operator / Earned December 28, 2026. It's yours for good." with all three stages ticked. The robot drove all three stages (390 s in all). TotalXP stayed 15,875, the Certified time didn't change, and no certificate showed (picture 05). I didn't see the words "Course finished again. Well driven" (not checked). |
| A save that already holds the credential | **Pass.** This was a fresh Play with Certified 8 days back and nothing seen. It showed "December 20, 2026" with no XP line, and TotalXP didn't change. After Close, Seen was saved as true. In that Play it didn't come back: not during the job, not after it, and not after the call. "Not again next time" can only be read from the saved flag here, because every Studio Play starts a new save. |
| A call answered while it waits | **Pass.** The certificate stepped aside when a call rang (77.5 s). Ms. Rivera's call rang out (my tap missed), and it came back at 89.7 s. Then Mr. Ortiz's call was answered by a real tap (112.8 s), and it came back 0.3 s later, over the new job (113.1 s). Before it had ever shown, an answered call's job kept it waiting until the job ended (it came up at 72.5 s, ahead of the level-up cards). |
| A call and a level-up card at the same moment | **Pass on the computer, see the note on the phone.** On the computer, SetLevel 14 brought the certificate first (1.0 s). The level-up card came 0.1 s after Continue was clicked, so it came after the certificate as designed. On the phone, a ringing call covered both, and both waited. |

- **Note (the phone, not a finding).** In the phone Play, the dev SetLevel's level-up card came up at
  0.6 s. The server's once-a-second course update hadn't arrived yet, so the card was read first ("one
  that's up already is read first"). After the certificate was closed, the remaining level-up cards didn't
  come up in the 8 s I watched after the job ended. Both came from a dev jump from Level 1 to 14, not
  from play.
- **Note (keyboard on the phone).** When the phone is played with keys (after an E press), the "P Phone"
  hint and the peeking phone draw over the certificate's Continue at 749 wide. With touch they don't show.
  On the computer they sit at the bottom right (hint x 1079–1155, y 597–627), clear of Continue (x
  495–915, y 542–586). Picture 18.

## World

| Check | Result |
|---|---|
| 1. The square past the planters and posts | **Pass.** 12 of 12 walks with the widest body were ok: the three gaps in the z −1022.6 posts, the three gaps in the x 37 posts, between the boulevard planters, past both planter edges, between the south gardens, and by the NE and SE corner planters. The phone shows near-black posts, sandstone sides and flowers inside them (picture 08). Not new: the body steps up onto a planter rim (+1.4) and crosses the bed, and touch's auto-jump hops a post (+6.9). |
| 2. The shop past the flower stand | Walks pass; **the stand fails** (above). |
| 3. The notice board on the phone | **Pass.** Blank cards and coloured pins. The run club's card is the only picture, with a red pin, and there's one small dark mark beside a pin. No lettering (picture 07). |
| 4. Mr. Langford | **Pass.** He isn't in Workspace (the only "Langford" there is his office desk set, no figure). ResidentDrafts holds the 3 first-draft and 7 second-draft models. |
| 5. Town Hall's records shelves | **Pass** (details below). |

The Town Hall shelves (check 5):

- **The sweep reaches its stops.** The TownHallInside job was answered by tap, and the broom was in hand.
  All 36 records-room dust spots were swept (122 in the job). I stopped with 82 of 122 left.
- **The body stops at the panel's face.** The body's front stopped at −504.51 / −504.52 against the back
  shelf's face at −504.50, and at −471.49 against the front shelf's −471.50. This held at x −180, −175,
  −170.2 and −166.
- **No box sits on air.** Shelf 1 has 56 boxes, in rows at 3.0 × 16, 4.9 × 14, 6.8 × 13 and 8.7 × 13. Shelf
  2 has 60, in rows at 3.0 × 14, 4.9 × 14, 6.8 × 16 and 8.7 × 16. The top board's underside (11.50) is
  above the top row's tops (10.00). Each shelf has its Back, 4 boards, 2 end boards and a plinth.
- **The end boards touch no wall or window.** They are at x −183.98..−183.92 and −161.55. They only share a
  zero-depth face with the StoneTrim.Quoins union's box (0.06 × 8.95 × 0.00). The plaster's inner face is
  at −184.00.

## Condo A2 as a tester (Interior Design)

Entered through the front door's test entry by E, then walked in. These were checked on the iPhone 17 Pro
sideways and on the computer.

| Check | Phone | Computer |
|---|---|---|
| Kitchen metal is the paler silver, nothing gold | **Pass.** 58 kitchen parts (fridge, handles, tap and others) and one fitted part named body_geom are 238, 236, 231, SmoothPlastic, shine 0.20. No handle, tap or mixer is any other colour. The kitchen looks a light silver on the phone (picture 10). | **Pass**, the same parts (picture 17) |
| The bath's mixer, riser and shower head | **Pass.** Bathroom.Bath.Mixer, Riser and ShowerHead are 238, 236, 231, shine 0.20. On the phone they read pale silver, not brass or charcoal (picture 09). | **Pass** (read only, no picture) |
| Each look draws, no towel rail, no mirror edge | **Pass.** Plain 314 parts; Modern Comfort, Urban Living and Natural Retreat 334 each. 62 pale-silver parts in every look, 0 rail or mirror-edge parts. | **Pass**, the same counts |
| An ordinary player sees none of it | Not checked live: in Studio everyone counts as a tester (HomeTestService's gate). | not checked |

The ceiling lights' rims (196, 196, 192, Metal) and the worktop's edge (214, 211, 205) are other parts and
were not part of this change.

## The dealers' doors (Executive Development)

| Check | Economy Motors | Premier Automotive |
|---|---|---|
| Open from outside (E) | **Pass.** Both leaves swung out to the street (+0.90 from the doorway each). | **Pass.** Both leaves swung out (+1.08 each). |
| Open from inside (E) | **Pass.** Both leaves swung out (+0.90). | **Pass.** Both leaves swung out (+1.08). |
| Walk through with the widest body | **Pass**, in and out | **Pass**, in and out |

The left leaves carry OpenAngle −95 (hinges x 346.08 and 272.23) and the right ones +95. The doors close by
themselves within about a second after the body passes. One walk out "stuck" because the doors had
already closed behind me, which is how they should behave. Opened from inside, the walk out was fine.

## Calls and greetings (Department 12 and Gameplay)

- **Greetings, iPhone 17 Pro upright: pass.** All four were whole, with no "…" (pictures 11–14):
  - Mr. Ortiz's long call: "Hi, this is Mr. Ortiz at Westbridge Produce. I need help with a sweep of the
    staging and the pickup hall. …";
  - Mr. Ellis;
  - Mrs. Ingram (TextFits true);
  - Ms. Jensen.
- **Mr. Ortiz on the computer: pass.** It showed only the job's line, "Staging and the pickup hall are a
  mess of wrap and dust after the morning loads.", whole, with no "…" (picture 15).
- **Decline by mouse click on the computer: pass.** The Decline button's Activated fired, and the call
  ended.
- **Decline by tap, upright: pass.** Mrs. Ingram's call. My first two upright taps were placed from the
  smaller phone's layout and missed, so those calls rang out as "Missed", which is right for a call nobody
  answers.
- **Answer by tap, sideways: pass.** Twice (Mr. Ortiz).
- **The phone turns itself back sideways.** With the phone put away, the game sets the screen back to
  sideways (PlayerGui.ScreenOrientation LandscapeSensor). It turns upright only while the phone is open
  with "Rotate: On". This is as designed, as far as I can tell.
- **Seen, not a finding:** the first time a customer rings in a Play, the portrait can be a blank circle
  for a moment (Mr. Ellis upright, Mr. Ortiz on the computer). It had loaded by the next read.
- **Level 15 off: no property call or notice** in any call rung or seen this turn.
  This is not a full check of the notices list.

## Not checked

Everything below has no output this turn:

- **Gameplay turn 2:**
  - 1, the windows at Lakeside, the Travel Center, The Copper Spoon and Junction;
  - 2, the sweep and litter pins in Maplewood and Westbridge;
  - 5, the gold trail on foot, driving and on a dog walk;
  - 6, Lakeside's front windows from the warehouse door.
- **Department 12 turn 1:**
  - 1, 2 and 3, the bell's taps and pulls, and the bigger and upright phones;
  - 4, 5 and 6, the window, sweep and litter counts, and "Next step" at 85%;
  - 7, Quit never covered;
  - 9, the cash-only confirm sheet;
  - 11, Mrs. Henderson's short call;
  - 12, "Preview in your home" on one line;
  - 13, Mr. Hayes's call with the Cruiser bicycle.
- **The iPhone 7:** nothing.
- **Leftovers:** the double doors upright and on the iPhone 7, the truck stop restrooms during the
  restroom job, and Answer or Decline after getting out of the pickup.

## Pictures

`captures/qa-turn7-2026-12-28/` (not committed): 01–18, named for what they show. The certificate
pictures show the test account's name, so they stay out of the repository.
