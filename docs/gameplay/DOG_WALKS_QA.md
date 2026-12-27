# Dog walks, Fleet Wash Route, Paint Sprayer: QA's Studio turn (2026-12-27, 12:52 to 14:02)

T&L handed Studio over at 12:48. Executive Development's save comes next. Studio's Edit was not
changed and nothing was saved.

**Where it ran:** Play only, on the device simulator (iPhone 17 Pro, landscape). At the start, Edit
matched item 3 of the save notes: the 23 modules by length and sum, with Gameplay's corrected
Config/Jobs (147397 / 2033686453). `DOG_WALKS` was true, `FORKLIFTS` false, `LEVEL_14` true. Edit
was the same at the end. The probes were Play-only scripts. No QA objects are left in Edit, and the
simulator is back on the computer view.

**The save:** Studio starts a new save on every Play ("no real save to copy"; API access is off), so
an existing save can't be loaded. I rebuilt one with the test tools instead: Level 10, then 11, 13
and 14, 40 stars, $8,000. Westbridge's 18 customers were introduced as a player there would know
them (Maplewood's were met by playing). The Four-Dog Walk was finished before the higher levels.

Every result below comes from probe output or a capture taken during the turn.

## Results

| # | Check | Result |
|---|---|---|
| D1 | Calls at Level 10 | **Pass.** The only dog walk offered is the Four-Dog Walk, from Mrs. Morgan, Ms. Rivera, Mr. Davis and Mr. Alvarez. With Preferred Work set to Animal Care, the first call was Ms. Rivera's Four-Dog Walk, 30 s in. |
| D2 | Calls at Level 11 | **Pass.** Before the Westbridge customers were met, only the Four-Dog Walk was offered. Once they were met, the Lake Dog Walk was offered by Mrs. Bennett only, as the plan says. Mrs. Bennett called on the 7th call ("…round the lake, with Ms. Tran's Scout"). |
| D3 | Calls at Level 13 | **Pass.** The Four-Dog Walk (all 4 callers), the Lake Dog Walk (Mrs. Bennett and Ms. Tran) and the Neighborhood Dog Walk (Mrs. Chen and Ms. Vasquez) were offered. With Animal Care preferred, 4 of 7 calls in one stretch were dog walks. |
| D4 | Four-Dog Walk (Ms. Rivera, Level 10) | **Pass.** $375, 215 XP, $75 tip, quality 100. 173.2 s from answering: at the door after 16.2 s, then 157 s of walking. |
| D5 | Lake Dog Walk (Mrs. Bennett, Level 11) | **Pass.** $345, 245 XP, $69 tip, quality 100. 233.8 s from answering: 65.3 s to Mrs. Bennett's work, then 168 s. Scout's stop is on Town Hall's back step, and it counted. |
| D6 | Neighborhood Dog Walk (Mrs. Chen, Level 13) | **Pass.** Answered by a real tap on the phone's Answer. $345, 245 XP, $69 tip, quality 100. 215.4 s from answering: at the door after 54.3 s, then 161 s. The dog follows, the trail's dots show, and the job bar reads "Collect the other dogs 0/2". |
| D7 | Phone taps (simulator) | **Pass.** The level-up card's Continue worked by tap, which it didn't with the desktop mouse. Decline and Answer on a call worked by tap. One call (Ms. Vasquez's Neighborhood walk) was **Missed** because my tap came after it stopped ringing. That's my slowness, not the game's. Mrs. Chen called again later. |
| D8 | Two players at once | **Not checked.** The tools can only start a one-player Play. Studio's local server with two clients needs someone at Studio to press Start. |
| D9 | Fleet Wash Route with the free sponge (StandardCarCare; the save owns no kit) | **Pass.** $345, 245 XP, $35 tip, quality 99, all 5 vehicles. The tools were Sponge@3.8, Hose@3.6 and Cloth@3.8, as configured. My driver lost 217 s on Junction's van (its own fault, see W2), so the time is not a measurement. |
| D10 | The van's windshield marks with the sponge, standing on the ground (Junction's van, marks 70–79) | **Pass.** Standing against the nose, at the middle, left and right, cleared every mark but 79, the top right corner (−218.5, 6.5, −855.2). From the east side at the windshield, 79 cleared too. From the sides alone, 70, 72 and 76 (front middle) don't clear. Every mark can be reached from the ground. |
| D11 | Paint Sprayer bought by tapping in Shopping | **Pass, with one phone problem (W1).** Level-up card's Open → the sprayer's page → scroll → Buy for $1,000 → Confirm. Cash went from $9,658 to $8,658. It now shows as owned and is equipped as the paintbrush. The screen says "Purchase complete… selected for all 7 jobs it fits", and the page says "In use on every job it fits". |
| D12 | The sprayer at a fence | **Pass.** Mr. Alvarez's Fence Painting in Maplewood (62 marks) took 15.3 s: $200, 85 XP, $40 tip, quality 100. The player held the PaintSprayer model (Motion = Sprayer). |
| D13 | The sprayer on a lane | **Pass.** Gateway Drive's bike lane (Mrs. Bennett) took 58.1 s: green 40.6 s, white line 17.4 s. $220, 165 XP, $44 tip, quality 100. The steps say "Paint the green" and "Paint the white line". |
| D14 | The Laundry Collection's $220 | **Pass, on the call card.** Mrs. Chen's call reads "Laundry Collection: Four Stops · 4 packages", $220, 180 XP, 105 s, matching Config (Logistics 90). It only rings once the player owns a bike with the cargo basket. Without one, nobody offers it, which is right for a ridden round. **Not ridden** in this turn: Gameplay rode it in 109 s. |
| D15 | The trail on an ordinary job | **Pass.** Mr. Alvarez's Pressure Washing put 72 guide dots along the sidewalk to "12 Oak Ln", as before. |
| D16 | Players see nothing of the forklift | **Not checked by QA; checked by T&L.** T&L checked the player's side after its last change (queue file, "T&L's short turn"): with no test started there was no forklift, no prompt and no copy of the models. Only Config/Jobs changed after that, and `Levels.FORKLIFTS` is false in the saved version 142. QA's own client search is on the list for QA's next Studio turn. |

## What to know (not blocking)

- **W1. The Buy button starts mostly hidden on a phone (iPhone 17 Pro, landscape).** On the
  product page the Buy button sits at the bottom of the card. Only a thin strip shows, and the
  phone's home bar covers it. A tap there went to the home bar, sent the phone to its home screen,
  and bought nothing. After scrolling the card up, the tap bought it. A player who taps the strip
  first lands on the home screen. For Department 12, if it wants to change it: keep the Buy button
  above the home bar, or start the page scrolled so the button shows.
- **W2. On a phone, walking into a van's nose hops the player onto its roof.** Junction's van has one
  collider, 6.8 tall. With the phone's automatic jump, walking into the front made the character
  jump onto the roof every time I walked it into the front (washing from the roof still counted). With automatic
  jump off it stops at the nose, which is how D10 was tested.
- **W2a. The drop under the map was my driver's doing, not a player's.** Once, the character
  dropped under the map beside that van (Y −503) and came back at home. My driver started the job
  by setting the body at the job's target plus 3 studs. For the Fleet Wash Route that target is the
  middle of Van1 (−221.25, −0.3, −850.03), so the body landed at Y 2.7, inside the van's collider
  (Y 0.9 to 7.65). In run 1 the same teleport left the body at Y 0.5, half under the paving
  beside the van. A walking player can't get inside the collider. Gameplay couldn't make it
  happen in about 350 s of walking, turning and 263 automatic jumps against the van.
- **W3.** Preferred Work at Level 11 brought 1 dog walk in 7 calls. Only the Lake Dog Walk was
  left, as the Four-Dog Walk had just been done. At Level 13 it was 4 in 7.
- **W4.** After my test jumped levels, Shopping's banner said "New at Level 11 · 11 new products"
  at Level 14. That came from the jumps, since the save never opened Shopping at 11. A player
  levelling normally sees each banner in turn. Not a fault as far as I can tell.

## Not done in this turn

- QA's own search of the player's side for the forklift (D16): Executive Development's 12:50 message asking for it reached QA after the turn. T&L checked it. It's on the list for QA's next Studio turn.
- Two players at once (D8): the tools can't start it.
- A real, existing save: Studio can't load one.
- The Laundry Collection ridden end to end (D14): the call's figures only.
- How the sprayer's hiss sounds: nobody listened.
