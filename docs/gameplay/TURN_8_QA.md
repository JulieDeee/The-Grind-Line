# Turn 8: QA's check of the coming save (2026-12-29)

What was checked: Gameplay's turn 7 (main 0566b3e), in Edit and not saved, with Level 15 switched off.
QA played it in Play only. Nothing was written in Edit and nothing was saved. Studio goes back to
Executive Development, which checks and saves next.

**Result:**
- **Passed:** both new pays, on the call and at the end; seven of the eight job kinds; the thank-you
  messages; Shopping; no Level 15 rings.
- **Not finished:** the counter job I chose, Apartment Cleaning. It stopped at 80% on its furniture
  step (section 2).
- **Script errors:** none from the game. The only errors in the console came from QA's own probe
  commands.

## Edit, before Play and after

Both times, Edit matched Gameplay's TURN 7 table:
- 534 scripts.
- All 26 changed scripts, plus Levels and PhoneController, have the listed sums. For example:
  - JobService 254371 / 1109876126
  - Jobs 188411 / 658298082
  - Items 37506 / 570827554
  - CallService 38795 / 275312893
  - WorkController 84011 / 553638268
- QA_ and GP_ objects: 0.
- Parts in the workspace: 72,557.
- `Levels.LEVEL_15 = false`.

After Play, the simulator was set back to "default".

**The test player:**
- A new Studio save (API access is off).
- Level 14, set with DevAction SetLevel.
- $3,000, set with SetCash.
- On the computer view.

## 1. Both new pays: pass

| Job | On the call | At the end | Cash, TotalXP |
|---|---|---|---|
| JunctionOfficeWindows (Mr. Hayes) | "Office Windows", "$190", "⚡ 150 XP ⏱ 90 s 🧤 No gear" | pay=190, xp=150, tip=38 (quality 100, Perfect) | $3,000 → $3,228; 15,625 → 15,775 |
| LakesideGrounds (Ms. Parker) | "Lawns and Dock Apron", "$375", "⚡ 265 XP ⏱ 3 min 🧤 No gear" | pay=375, xp=265, tip=0 (quality 89) | $3,228 → $3,603; 15,775 → 16,040 |

- Both were played to the end. Junction's windows reached 182 of 182 spots. Lakeside's mowing reached
  93% and its apron wash 85%.
- JunctionInside wasn't played. In Play, its config still reads $375 and 265 XP.

Things noticed on the way:
- **Junction's east windows:** the parked cargo bikes (Fleet.CargoBike1 and 2) stand in front of
  some of them. My walker had to stand at an angle to reach those. All 14 windows were finished.
- **Lakeside's tent yard:** the only way in is the 10-stud gap in its north fence (x −329 to −319),
  reached along the strip by the warehouse wall. This test avatar walked it without a jump. The strip
  is already known.
- **Lakeside's dock apron:** this is the sunken truck well. The spots next to the parked box truck's
  rear (around −358, −686) never cleared, even with the jet on them. The job still reached 85%.

## 2. One job of each kind that shares changed code: 7 of 8 passed

| Kind | Job | On the call | At the end | Result |
|---|---|---|---|---|
| Windows | JunctionOfficeWindows | (section 1) | (section 1) | **Pass** |
| Mowing | LakesideGrounds, step 1 | (section 1) | 93%, then "Next step" | **Pass** |
| Pressure washing | LakesideGrounds, step 2; CopperSpoonGrounds, step 2 | | 85% and 89% | **Pass** |
| Leaves | CopperSpoonGrounds (Ms. Moretti) | "$220", "165 XP", "105 s" (rang by itself) | pay=220, xp=165, quality 94; $3,603 → $3,823 | **Pass** |
| Detail | LotDetail (Ms. Young) | "Lot Detail · 5 cars", "$315", "⚡ 225 XP ⏱ 2 min" | pay=315, xp=225, quality 91; $3,823 → $4,138 | **Pass** |
| Grocery route | GroceryDelivery (Mrs. Henderson) | "$45", "⚡ 20 XP ⏱ 60 s" | pay=45, xp=20, quality 85; $4,138 → $4,183. At the door: "Right on time. Thanks a lot!" | **Pass** |
| Garden | Gardening (Mrs. Henderson) | "Garden Cleanup", "$50", "⚡ 25 XP ⏱ 90 s" | All four steps. pay=50, xp=25, tip=10 (100%, Perfect); $4,183 → $4,243 | **Pass** |
| Restroom or counter | HouseCleaning (Mr. Davis, "Apartment Cleaning", "$175", "⚡ 75 XP ⏱ 60 s") | | Step 1 (litter) done. Step 2 (dust the furniture) **stopped at 80%** | **Not finished** |

**The detail's pay.** A detail's cars come from the player's level: Level 14 gets 5 cars, so $315,
not the $145 written in Jobs. That is the Level 11 to 14 design. Turn 7 changed the call's car count
from `#cars` to `carCount`. For a lot detail, `chooseCars` returns the same number either way
(`return keys, #keys`).

**Apartment Cleaning, Maplewood Apartments unit 2A.** Two things went wrong:

1. **The front door.** Its Open prompt never showed to the test client. `PromptShown` didn't fire,
   E did nothing, and `InputHoldBegin` didn't trigger it. I opened the door with a probe that called
   `DoorService.hold(door, 40)`. This may be the tools: it is **not shown to be the game's fault**.
2. **Ten furniture spots never cleared.**
   - Where they are: 7 on the dresser top's far row (x −43.7, z −41.7 to −36.1), where the dresser
     stands against the wall; and 3 on the back row of the desk (z −60.1), which stands against the
     back wall with its chair in front.
   - What I tried:
     - Pressed against the dresser's front, the cloth's work point was 1.2 studs from those spots.
       Its reach is 1.6.
     - From the dresser's south end, the work point was about 0.7 from (−43.7, −41.7).
     - The desk's front row did clear.
   - In every case, nothing cleared and no progress message came back.
   - The bar is 85%, so the job couldn't be finished, and it wasn't quit.
   - Turn 7's new furniture wiping covers the Community Center's rooms, which are still switched
     off, not this apartment. **I did not check whether version 158 does the same.**

Gameplay played Truck Stop Cleaning (a restroom) with the switch off in turn 7. That remains the only
restroom job played to the end.

**The call and its thank-you: pass.**
- Mr. Hayes's real thank-you arrived after the windows: "I can see the street clearly through the
  windows again. Thanks!"
- Ms. Parker sent her referral to Ms. Moretti instead. Thank-yous come by chance (MessageService:
  "maybe a thank-you").
- Turn 7 changed MessageTexts for LakesideGrounds, so I forced both thank-yous with DevAction
  Messages "Thanks":
  - Lakeside: "It looks much cleaner out there. Thanks!"
  - Junction's office windows: "The windows are sparkling. Thank you!"

## 3. Shopping: nothing new listed, the tools as they were: pass

On the phone:
- The home page: "NEW AT LEVEL 14 · 1 new product · Paint Sprayer".
- The category counts: Equipment 15, Vehicles 4, Clothing 10, Accessories 5, Home & Furnishings 46.
  Equipment's 15 is the number LEVEL_15_SWITCH_OFF_QA recorded.

In Items:
- `Items.LIST` has 92 entries in Play.
- Items has the same item entries before and after turn 7 (306a74c and 0566b3e). Turn 7's changes
  to Items are:
  - job ids added to the tools' lists, then filtered out (LEVEL_15_JOBS, LATER_JOBS);
  - a `Rinse` reach on the Pro and Commercial pressure washers.
- No tool's job list holds a pending or missing job.
- The Wide-Deck Mower is used on 20 jobs, exactly version 152's list.
- No live job rinses with the pressure washer: live Rinse steps use the Hose. So the new Rinse reach
  changes nothing while the switch is off.

## 4. No Level 15 job rings, and no property call: pass

- `LEVEL_15 = false`, and 43 jobs are pending. None of them is in CallService's callable list, and
  none is in its offers.
- One job unlocks at 15 or above and isn't pending: SawyerParkingPainting, at Level 17. Julie moved it
  there on 2026-12-27 (commit 43f5b28), so it was already in earlier saves. No Level 14 player can
  reach it.
- The phone's Recent calls listed Becker, Ingram, Hayes, Parker, Bennett and Harper. There was no
  property call.

## Not checked

- JunctionInside played to the end.
- Apartment Cleaning's end and its pay.
- Whether the apartment's door prompt shows to a real player.
- A real phone.
