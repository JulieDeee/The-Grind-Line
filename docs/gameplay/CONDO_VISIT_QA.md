# The testers' condo visit, version 145 plus items 9 to 11: QA's play (2026-12-27, night)

Executive Development's item 12. Studio was version 145 plus items 9, 10 and 11, in Edit, not saved. Two
plays, from 21:39. No save. Nothing changed in Edit except Interior Design's two non-tester probes, added for
the second play and removed after it by their exact names. Everything below is from this turn's probe output,
taps and pictures; anything not seen says "not checked".

**At the start (Edit):** every script in items 9 to 11 matched the save notes (length / h*31):
- `Interiors` 23180 / 1787298107, `InteriorLayout` 45594 / 311730047, `InteriorDraw` 11027 / 1345680216;
- `InteriorController` 14140 / 949403692, `HomeTestInside` 9129 / 1713210888, `HomeTestService` 7008 / 1532333068;
- `init.client` 2431 / 433588757, `init.server` 3317 / 1803384394;
- `InteriorRecord` 7727 / 97934301, both HomePlans 18488 / 259776531, `OfficePark` 122621 / 2140680131;
- `HomeService` 10331 / 583223486, `HomeLayout` 5746 / 1048241796.

Other checks:
- `ServerStorage.InteriorProps`: 13 models, SampleTableForFour among them.
- `ServerStorage.InteriorDesignCandidates`: there.
- No `Workspace.Interiors`.
- Simulator on "default".
- One leftover that isn't QA's: `ServerStorage.TL_CarCandidates`.

**The test save:** a new Studio save each play (API access is off). Level 1 for the visit. Level 14 and $2,000
from the testers' DevAction for the studio and the job. No Robux item was touched.

## 1. The visit from A2's front door, both phones, every look: PASS

**The way in, on the iPhone 17 Pro sideways, by real taps:**
1. Outside Linden Court Apartments: the glass entrance's "Open · Test entry" prompt, tapped. It opened.
2. Walked in and up the stairs to A2's landing: 3.8 s, no stalls.
3. A2's front door's "Open · Test entry" prompt, tapped. It opened.
4. Walked in. The switch appeared 1.0 s later, already reading "Look: Modern Comfort".

**What the visit opened on**, read with Interior Design's probes:
- Modern Comfort, drawn in 0.37 s, 15 pieces;
- 334 parts, 8 lights on, 0 of A2's 7 blind cloths showing;
- HomeTestProps 30 models.

The first draw was 0.37 s, not the expected 3 s: Modern Comfort's pictures were already in Studio's cache.

**iPhone 17 Pro, sideways.** Each choice: tap "Look: …", then tap the row.

| Choice | Drawn in | Parts | Lights | Blind cloths showing |
|---|---|---|---|---|
| Urban Living | 0.44 s | 334 | 8 | 0 of 7 |
| Natural Retreat | **2.86 s** (its pictures loading) | 334 | 8 | 0 of 7 |
| Keep it plain | 0.12 s | 314 (the flat alone) | 8 | 0 of 7 |
| Modern Comfort again | 0.13 s | 334 | 8 | 0 of 7 |

Placement:
- The switch sits at x 450–620, y 58–102 (gui), clear of the Level pill on the left.
- The testers' Drive test button starts at 628.
- Its open panel (four rows, y 114–308) stays left of the phone and jump buttons.

**iPhone 7, sideways (switched during the play).** All four choices again by tap: Urban Living, Natural
Retreat, Keep it plain, Modern Comfort.
- Each drew in 0.13 to 0.17 s, with the same part counts, 8 lights and no blind cloths.
- The switch sits at x 366–536, clear of Drive test at 544.
- Note: the job bar's Quit and Move on buttons have their place under the switch (x 382–438, y 51–96). Both
  were hidden, with no job on, so nothing overlapped. A job running while a tester is inside A2 wasn't checked.

**What each look showed** (pictures):
- Modern Comfort: cream sofa, low TV unit, the print.
- Urban Living: orange sofa, walnut TV unit.
- Natural Retreat: green walls, light wood, its own sofa and bed.
- Keep it plain: empty rooms, lights on.
- Kitchen A, straight on: white units, handles on posts, the black oven and hob, light grey steel on the
  fridge and hood. It matches section 14's description.

**The visit ending:**
- Walked out of A2 with the widest body, down to the street (5.0 s, no stalls). The look stayed on.
- Walked on: about **101 studs from the flat's middle** the drawing went, and `[ID9] endTest LindenApartmentsA2`
  printed. The switch hid, and all 7 blind cloths came back.

**The balcony:**
- The look stays while standing on it, and back inside.
- I put the character there: A2's balcony door (`Shell` "Window.Living.2") is fixed glass, which collides
  and has no prompt, so it can't be walked through.
- That's the shell, which items 9 to 11 didn't change. Not a visit fault.

**A new console line**, three times, the first time Natural Retreat drew on the iPhone 17 Pro:
"ContentId: rbxassetid://105541074659193 failed due to: No asset content representation found while
do_not_fallback_to_baseline is set to true."
- That id is the Natural Retreat bed's picture (`Config/Props.luau`, NaturalRetreatBed).
- ContentProvider reports that picture's fetch as Success, and the bed was drawn with it.
- It didn't print on the iPhone 7's draws. I read it as Roblox looking for a phone-sized copy first; for
  Interior Design to judge.

## 2. The furnished rooms, tallest and widest bodies: PASS

**Bodies (applied in the play):**
- tallest: height 1.05, Rthro, proportion 1; hip 2.78;
- widest: height 1.05, width 1, depth 1, classic shape; hip 2.11, shoulder span 3.61;
- the player's own body put back after (hip 2.01).

The visit's furniture never collides (0 of the 334 drawn parts), as the swappable-interior standard says
(section 4: "Furniture never collides, so nobody can get stuck"). So what can block a body is the flat's own
walls and doorways.

**The route, with Modern Comfort drawn:**
- the living room's middle, the sofa's front, the TV's front;
- the kitchen in front of the sink, then in front of the oven;
- the table: near side, far side, front end;
- the hall by the laundry;
- the bedroom: the bed's foot, the wardrobes' front, the dressing table, the bed's left and right sides, the
  chest;
- the bathroom: its middle, the bath, the basin;
- back to the living room, then the front door from inside.

**Results:**
- **Tallest:** every point reached, no stalls, 29 s in all.
- **Widest:** every point reached, no stalls, 26 s in all. Then out of the front door, down the stairs and out
  of the building: 5.0 s, no stalls.
- Pathfinding planned every leg with a 1.6-stud agent radius.

## 3. A simulated non-tester: PASS (simulated, not a real account)

Interior Design's `not-tester-probes.luau`, added in Edit for this play only:
- `ServerScriptService.GP_ID9NotTesterServer` makes HomeTestService.allowed answer no;
- `ReplicatedFirst.GP_ID9NotTesterClient` does the same for HomeTestEntry.allowed.

**The console:**
- both probe lines printed: "[ID9] server: … answers no" and "[ID9] client: … answers no (loaded true)";
- then `[HomeTestEntry] off …`, and never `on`, so the door part counts.

**What the non-tester got:**
- At the building's glass entrance: no prompt on screen, no test door prompt anywhere.
- On A2's landing by its door: the same.
- Standing on A2's floor (put there, as someone who got in another way would): after 6 s, no switch, nothing
  drawn, no HomeTestProps. The flat is empty with its own lights (picture). The blind cloths go up inside, as
  in version 145.
- Not checkable in Studio: a real second account on Grind Line Test.

## 4. The studio home: PASS

- The play opened in the studio, Studio1A. A new save's studio has no spots or decorations filled
  (`{current: Studio1A, decor: [], spots: []}`), and Workspace.MyHome is empty, as in version 144's play.
- **The lamp:**
  - bought: the Modern Comfort Floor Lamp, $60, by the BuyItem call (not by tap this time; item 8 checked the
    Buy button by tap). $2,000 → $1,940, and the shop put it in its place: `spots: {FloorLamp: …}`;
  - drawn in Workspace.MyHome at (−87, 6, −44.5), the same place as in version 144's play;
  - put away (Clear) and placed again with the Home app's call: gone, then back in the same place;
  - teleported to Westbridge and back: still there.
- In the picture, the studio's own bed, dresser and plant are there as before, with the lamp beside the bed.
- Not checked: a decoration hung and moved (Interior Design did one in item 9), and coming back in a new
  session.

## 5. One ordinary job: PASS

**Gateway Bike Lane Painting** (Mr. Bennett), called with the testers' RingJob and answered:
- finished in 74.1 s, all its marks;
- paid $220 + 165 XP (the config's), tip $44, quality 100.

My driver started near the job. Its first two tries, from the studio and from behind Town Hall, couldn't plan
the walk there: a limit of my driver, not the game.

## The console

No new game errors. Only the known Studio lines:
- DataStore "StudioAccessToApisNotAllowed";
- "TexturePack property set failed to upload";
- "rbxassethash … Request asset was not found";
- "rbxassetid://203785492 … Asset type does not match".

Plus the bed picture line above. Mine:
- "rbxassetid://100381624719736 … Asset type does not match" ×3: my probe preloading the bed's mesh id;
- "Window is not a valid member of Model …Shell": my lookup of the balcony door;
- the Assistant's "changed camera type".

No errors from HomeTestInside, HomeTestEntry, HomeTestService, InteriorController, InteriorDraw or
HomeController.

## Left as found

- Both plays stopped. The simulator is back on the computer view ("default").
- The two GP_ probes were removed by their exact names; no QA_ or GP_ object is anywhere.
- Every script listed above has the same length and sum after as before.
- 13 models in InteriorProps; InteriorDesignCandidates kept as item 11 left it.
- No Workspace.Interiors or GP_Interiors. HttpEnabled false, StreamingMinRadius 3000.
- Only `ServerStorage.TL_CarCandidates`, which was there before.
- Nothing saved.
