# Condo A2: the testers' Look switch and the balcony door, QA's check (item 21)

QA, 2026-12-28. Residential's three modules sit in Studio on top of version 153 and Gameplay's JobService
(item 21 (a)), not saved. There were two Plays: one as a tester, then one as an ordinary player using
Interior Design's two GP_ probes. I used the usual avatar and a Level 14 save (DevAction SetLevel).
Nothing was saved.

**Result: all five checks pass.** Each line below comes from probe output or a picture taken in these Plays.

## Studio before and after

| | Before | After |
|---|---|---|
| `Shared.Util.BalconyDoor` | 5074 / 312861500 | 5074 / 312861500 |
| `Client.Controllers.HomeTestEntry` | 18518 / 584414679 | 18518 / 584414679 |
| `Client.Controllers.HomeTestInside` | 11653 / 1205845367 | 11653 / 1205845367 |
| `Server.Services.JobService` | 234096 / 599208931 | 234096 / 599208931 |
| Scripts (Gameplay's count) | 515 | 515 |
| QA_ / GP_ objects | 0 | 0 (the two probes were removed by exact name) |
| `LEVEL_15` / GlobalShadows | false / true | false / true |

The sums are length / h*31. The simulator was switched by script and put back on "default" (LandscapeRight).

## 1. Quit and the job bar inside A2: pass

I was inside A2 with a job on. The job card closes itself after a few seconds, so I tapped the bar and then
Quit about a second apart.

| Phone | Switch | Bar / open card | Overlap | Quit |
|---|---|---|---|---|
| iPhone 7, sideways | 484–654 × 8–52 | bar 264–401 × 8–38; card 217–448 × 8–92 | none | "Abandon Assignment?" opens |
| iPhone 7, upright | 193–362 × 8–52 | bar 75–298 × 125–155; card 71–302 × 125–227 | none | "Abandon Assignment?" opens |
| iPhone 17 Pro, sideways | 568–738 × 8–52 | bar 306–443 × 8–38; card 259–490 × 8–92 | none | "Abandon Assignment?" opens |
| iPhone 17 Pro, upright | 219–389 × 8–52 | bar 132–268 × 125–155; card 85–315 × 125–209 | none | "Abandon Assignment?" opens |

Continue Working kept the job each time. Pictures: I21_i7_side_quit2, I21_i7_up_quit2, I21_17_side_quit,
I21_17_up_quit.

**Move on.** "Move on" only shows once a step's minimum is cleared and the step isn't finished. I took
Produce Lot Cleanup (78 pieces of litter, minimum 67). I walked to the pieces until 67 were picked up, then
went back into A2.
- On the bar, "Finish job" showed inside A2, on the iPhone 7 both ways. Sideways it was at 370–439 × 12–32;
  upright at 224–293 × 128–149. Neither touches the switch.
- On the card upright, "Finish job ✓" sits beside Quit, clear of the switch.
- One tap on "Finish job" upright ended the job: $155, 115 XP, quality 85.
- Not checked: Move on on the iPhone 17 Pro.

## 2. Drive test's list, Test saves' list and the switch: pass

Each list closes the other both ways, on the iPhone 7 sideways and upright and the iPhone 17 Pro upright.
This was read from the panels' Visible after each tap:
- the looks open, then Drive test: Drive test opens and the looks close;
- the switch: the looks open and Drive test closes;
- Test saves: Test saves opens and the looks close;
- the switch: the looks open and Test saves closes.

A look taps. The switch's label changed each time, and the list closed:
- iPhone 7 upright: Urban Living, then Modern Comfort;
- iPhone 7 sideways: Natural Retreat;
- iPhone 17 Pro upright: Keep it plain.

The very first look tap (iPhone 7 upright, Urban Living) didn't take, and the second did. Every later look
tap took at the first tap, so I can't call that a fault.

Not checked: the lists on the iPhone 17 Pro sideways. Residential checked those.

## 3. The balcony door: pass

All of this was on the iPhone 7, sideways, by tap.
- **Shut, it stops you.** Walking at it from the room, I stopped at z −986.0; the door is at −985.3. Closed
  from the balcony side, walking in, I stopped at z −984.5.
- **Open from the room.** The prompt turned to "Close" and the glass to clear and passable. I walked out to
  z −982.7 and back in to −988.8.
- **Close from the room.** It stopped me again at −986.0.
- **Open from the room, walk out, Close from the balcony.** I tried walking in, and it stopped me outside.
- **Open from the balcony.** I walked in to −988.7. Picture: I21_i7_balcony_walked_in.
- **On the server**, the door stayed shut and solid (Glass collides, transparency 0.2). The server has no
  TestEntry objects.

**Jumping: nobody got off the balcony.** I made 91 jumps with my own body, using ChangeState(Jumping):
- 56 jumps while walking at 14 points: along the front, both ends and the corner.
- 35 jumps from against the rail, pushing outward and up.

| | Furthest point reached | Clear wall |
|---|---|---|
| Out | z −979.81 | front wall's inside face at −979.3 |
| Sideways | x −379.18 to −358.83 | side walls at −379.7 and −358.3 |
| Up | y 20.0 | the balcony above (A4's slab) starts at 23.7 |

The clear walls reach y 23.5, and A4's slab starts at 23.7: a 0.2-stud gap, too small for anyone.

Not checked:
- the other three bodies (Residential's 184 jumps covered them);
- closing the door on someone in the doorway.

**A note for whoever checks the door next.** Two of my first taps missed. That was my mistake, not the game.
The prompt draws at WorldToScreenPoint, which is 58 px above WorldToViewportPoint on the iPhone 7.

On the balcony after closing, the prompt didn't show at first. It was in reach, but behind the camera, which
was still facing the garden. One swipe to turn the camera brought it back. A player will do that anyway.

## 4. An ordinary player sees none of it: pass

Interior Design's `not-tester-probes.luau` (item 9) was put in Edit:
`ServerScriptService.GP_ID9NotTesterServer` and `ReplicatedFirst.GP_ID9NotTesterClient`. Both printed their
"[ID9] … answers no" lines, and the usual "[HomeTestEntry] on" line didn't appear. They were removed by exact
name after the Play.

What I checked on the iPhone 7 sideways, at spawn, inside A2 and at the balcony door:
- no switch;
- no test prompts, and none shown;
- no part named TestEntry… on the client;
- on the server, no TestEntry objects, and no inside models sent (HomeTestProps empty);
- the balcony door is shut and solid: walking at it stopped me at z −986.0, and its glass collides;
- A2's front door is shut: walking at it from inside stopped me at x −352.4, with the door at −351.5.

Picture: I21_nontester_inside.

Drive test and Test saves still showed. Studio counts every player a tester for those, and the probes only
fake the home gate, so this is expected.

## 5. A real vehicle near A2: pass

I was on the sidewalk below the balcony, 33 studs from A2's door, so the visit was still on. I spawned the
Drive test Work pickup, which uses the game's own driving, and got in by its prompts. This was on the
iPhone 7 sideways.
- **Passenger seat:** DrivingRole Passenger, and the switch was hidden. "Get out" was in that corner
  (528–638 × 8–52). One tap got me out; DrivingRole cleared and the switch came back.
- **Driver's seat:** DrivingRole Driver, and the switch was hidden. Get out worked at the first tap and the
  switch came back.

Picture: I21_i7_in_vehicle.

Not checked: one of the player's own vehicles.

## Small things seen on the way

None of these is in Residential's change.
- **iPhone 7, upright: the Test saves panel runs off the left edge.** It starts at x −16, so its title reads
  "est saves (testers only)". On the iPhone 17 Pro upright it fits (11–271). Testers only; it's
  TesterController's.
- **iPhone 7, upright: "DEV · tap to show" overlaps "Continue Working".** It covers that button's bottom 5 px
  on the "Abandon Assignment?" dialog. A tap at the button's centre still reaches Continue Working. The DEV
  button is for testers.

## Console

No game errors in either Play. The only errors came from my own probes (wrong paths), not from the game.
Gameplay's five `[JobService] … has no … site` lines from item 20 didn't appear in this build.

## Not checked

- Two clients.
- A real phone.
- The bodies other than my own.
- Move on on the iPhone 17 Pro.
- The lists on the iPhone 17 Pro sideways.
