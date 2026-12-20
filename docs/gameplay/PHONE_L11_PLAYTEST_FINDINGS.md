# Level 11 playtest: the phone and screen findings (UI/UX & Phone)

Julie's Level 11 mobile playtest (version 94, Grind Line Test, 2026-12-19, late), section 4, assigned
to Department 12 separately from Gameplay's call investigation.

**Approved by Julie, 2026-12-19, late ("approve all"; docs/world/LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md):**

- **L8:** fixes 2, 3, 5 and 7, and call history (4) with the phone's groundwork, showing the amount
  actually paid. Gameplay reviews 3 and 7 (its `HudController` and `NavigationController`).
- **L9:** the clock shows the player's own local time (fix 6).
- **L10:** the 12 waiting files are committed (d10224b).
- **L7, T&L's:** the readout shows only in a vehicle, in the strip under the drive controls.

This is the investigation and the proposal. **Nothing is changed yet.** The causes were found by
reading the code and working out the text widths, then checked against Julie's nine screenshots
(`captures/level-11-playtest-2026-12-19/`, kept out of git). Each fix will be checked on a
phone-sized screen in Studio during its own turn.

**What the screenshots show:**

- **Readout over the panel:** "Not in a vehicle · ping 48 ms · frame 25.2 ms" lies over ACTIVE
  ASSIGNMENT (01, 05, 07, 08).
- **Business name clipped:** "yer Lumber & Building Supply, Commerc" (06).
- **Instructions cut off:**
  - "Stop 2 of 6 · Hartwell Hardware counter…" (01);
  - "📍 Head to Junction Freight & Parcel ·…", where the distance itself is cut (05, 08);
  - "Pick up the litter · 96% · 100% earns a…" (07).
- **Call history:** mostly declined Maplewood calls from the same seven customers, each with its own
  Call back button, with finished jobs mixed in (02, 03, 04, 09).
- **Badge:** 8, 10, 12, 13, 14 (01, 02, 09, 06, 08). In 02 and 09 the phone is open on Grind Line and
  still shows 10 and 12, so the number isn't missed calls (see 5).
- **Not raised by Julie** (sections 6 and 7 below):
  - the clock reads 3:36 in all nine;
  - in 01, the floating destination label lies across the Level 11 card.

## Summary

| # | Finding | Cause | Whose file | Size |
|---|---|---|---|---|
| 1 | Debug readout over the assignment panel | The driving test's readout, always on for testers, top centre | T&L (Dept 03): `DriveTestController` | Small |
| 2 | Mr. Sawyer's business name clipped on both sides | One centred line with no wrapping | Dept 12: `PhoneController` (call screen) | Small |
| 3 | Assignment instructions cut off | Step, progress and tip on one line in a 320 px card | Gameplay: `HudController` (Dept 12 makes it, Gameplay reviews) | Small |
| 4 | Call history full of repeats | One row per call, name and status only | Dept 12: `PhoneController` (Grind Line app) | Medium |
| 5 | Badge at 14 | Unread messages and new-unlock badges; declined and seen missed calls don't count | Dept 12: `PhoneController` | Small |
| 6 | Clock stuck at 3:36 | It shows the game world's time of day, which never moves | Dept 12: `PhoneController` | Small |
| 7 | Destination label over the Level card | The pin's label, near the top left of the view | Gameplay: `NavigationController` (Dept 12 makes it, Gameplay reviews) | Small |

## 1. The debug readout over the assignment panel

- **Cause:** T&L's driving test readout (`DriveTestController`, Vehicle Gameplay M0).
  - Testers see it all the time, even out of a vehicle ("Not in a vehicle · ping … · frame …").
  - It sits at the top centre (y 8, 56 px high, up to 560 px wide).
  - The HUD's ACTIVE ASSIGNMENT card is also at the top centre (y 12, 320 px wide), so the two
    overlap on every tester's screen. Julie's account is a tester.
- **Not the bike diagnostic.** `BikeTurnDiagnostic` (also T&L's, temporary, checklist Q-B2) only
  shows a Roblox notification (bottom right) after a sudden turn on a bike.
- **Proposal, for T&L:** keep the readout hidden until a tester turns it on from the driving test
  panel, or show it only while seated in a vehicle and away from the top centre. Department 12 won't
  edit T&L's file.
- **Where it can go (Department 12's answer to T&L, 2026-12-19):**
  - **On touch:** the bottom middle, below the drive controls: AnchorPoint (0.5, 1) at (0.5, 0, 1, −4),
    at most 28 px tall and 400 px wide.
    - The steer slider and the pedals all start 36 px above the bottom.
    - At −56 the band would sit between them and hit the slider and the brake on phones 844 px wide
      or less.
  - **On a keyboard:** above the keys hint, at about −40.
  - The phone (DisplayOrder 10) covers the readout when it's open, so it doesn't need hiding.
  - The top middle stays clear for the assignment card and the driving call strip.

## 2. The business name on the incoming call screen

- **Cause:** the place line (`📍 Sawyer Lumber & Building Supply, Commerce Park`, 49 characters, the
  longest of all customers) is one centred 13 pt line with no wrapping.
  - It needs about 320 px. The phone's screen is 300 px wide, and in the expanded sideways layout
    the caller column is 36% of the width, so it spills past both edges.
  - Next longest: Junction Freight & Parcel (43), Lakeside Event Rentals (40), Westbridge Travel
    Center (38).
- **Proposal:** let the line wrap to two lines.
  - Measure it the way the job name already is (7B), and move the quote and the job card down by
    the extra line.
  - Both layouts, upright and sideways. Nothing else on the screen changes.
- **The driving call strip (Dept 03's) is untouched.**

## 3. The assignment instructions

- **Cause:** the ACTIVE ASSIGNMENT card (`HudController`'s `JobTracker`) is 320 px wide with 14 px
  padding.
  - The instruction is one 13 pt line that is cut off with "…".
  - A Westbridge step reads, for example: "Step 2 of 3 · Set out the tables · 6 of 8 · Every chair in
    place earns a bigger tip" (about 80 characters). About 45 fit.
- **Proposal:**
  - Line 1, the instruction: the step and its progress, allowed to wrap.
  - Line 2, the tip hint: smaller and muted, allowed to wrap.
  - The card grows to fit (it already sizes itself by height). The pay, the progress bar, Move on
    and Quit are unchanged.
  - Ditto for "📍 Head to …" with a long address. The distance comes first ("📍 121 m · Junction
    Freight & Parcel"), so the one part that changes as you move is never the part cut off. Today it's
    the part cut off (05, 08).
- **Whose file (Executive Development, 2026-12-19):** `HudController` stays Gameplay's.
  - Department 12 makes fix 3 to this design, in a Studio slot when Gameplay has no `HudController`
    edit open.
  - Gameplay reviews it.

## 4. The call history

- **Today:**
  - The Grind Line app's "Recent calls" shows the last 20 calls (`Calls.MAX_RECENT`, Gameplay's
    config), newest first, one row per call.
  - Each row shows only the customer's name (red when missed), the status and how long ago, plus a
    Call back button.
  - When the same customers call again and again (Gameplay's selection issue), the list is the
    same few names, and the job and the district aren't shown at all.
  - In Julie's screenshots most rows are Maplewood calls she declined (Mrs. Foster, Mr. Collins,
    Mr. Russo, Mr. Davis, Mr. Nguyen, Mr. Wilson and Mr. Cooper), each with its own green Call back
    button. The few finished jobs get lost among them.
- **Proposal, display only:**
  - **One row per customer,** newest first.
    - Each row has the portrait, the name, the latest job and its place, and how many calls ("3
      calls").
    - The latest result shows as a pill (Finished, Missed, Declined).
    - Tapping the row shows that customer's individual calls.
  - **Two tabs: All and Missed.** Missed rows stay red and keep Call back.
  - **One Call back per customer, not one per call.** It's on the customer's row, and only while
    calling back is allowed (`Calls.canCallBack`, unchanged).
  - Built with the new phone kit, so it matches the redesign.
  - No change to the server's data, the 20-call limit or the save.
- **Where:** its own module, `GrindLineApp`, Department 12's, which is P12.2's planned shell split.
  - `PhoneController` keeps a one-line hook, and Department 03 reviews only the removal and the hook.

## 5. The badge at 14

The phone button's number is the total of every app's badge. Three things add to it, each with its
own rule.

| What | Counted while | Cleared when |
|---|---|---|
| Missed calls (Grind Line) | a call rang out unanswered, and wasn't called back | Grind Line is opened |
| Unread messages (Messages) | a message is unread | it's read, or Mark all as read |
| New-unlock badges (any app) | something new arrived at a level-up | that app is opened |

- **Declined calls never count.** A call that rings out ("Missed") does count, including one that
  rang out during a ride.
- **Level 11 and 12 add no unlock badges.** Level 10 adds six (Home 3, Shopping 2, Skills 1), which
  stay until those apps are opened.
- **At Level 11, Messages fills quickly.** Westbridge's welcome and its introductions arrive one every
  3 minutes, and thank-yous come after jobs. Ten or more unread messages in a long session is
  expected.
- **The screenshots narrow it down.** In 02 and 09 the phone is open on Grind Line and the button
  still reads 10 and 12.
  - Opening Grind Line marks every missed call seen, and declined calls never count. So none of
    those 10 and 12 are calls.
  - What's left is **unread messages** and **new-unlock badges**.
- **The number climbs about once per finished job,** not once per decline: XP goes 810 → 1,035 →
  1,135 → 1,410 → 1,735 as the badge goes 8 → 10 → 12 → 13 → 14.
  - That's how messages arrive at Level 11: a thank-you after a job, and a Westbridge welcome or
    introduction every 3 minutes.
  - Declining calls goes with it in time, but it isn't the cause. No message is sent on a decline.
- **So 14 is unread messages,** perhaps with a few Level 10 badges on apps not opened since. The
  count is working by its own rules.
- **The real problem is that the button doesn't say what the number is.** It mixes messages and
  "new" badges, with nothing to tell them apart.
- **Proposal:**
  - A test that plays a 50-call session (accepts, declines, ring-outs during rides, messages
    arriving) and checks every count.
  - A missed call stops counting once that customer's later call is answered or finished.
  - **Already decided: P12.2 decision 5, approved by Julie on December 18.** Numbers count things
    waiting (calls, messages), a dot marks new unlocks, and "9+" shows above nine.
    - The redesign's badges (step 2) were going to bring it.
    - This fix brings it to today's home screen and phone button now.

## 6. The clock stuck at 3:36 (not raised by Julie)

- **Cause:** the phone's clock shows the game world's time of day
  (`Lighting:GetMinutesAfterMidnight()`), refreshed every second.
  - No script ever moves the world's time, so it always reads 3:36 PM. The clock itself works.
  - The date line beside it already uses the player's real weekday.
- **Proposal:** show the player's own local time, as a real phone does (`os.date`).
  - Nothing else uses the phone's clock, and the world's lighting is untouched.
  - **Decided by Julie, 2026-12-19 (L9):** her own local time.

## 7. The destination label over the Level card (not raised by Julie)

- **Cause:** the gold pin over a job site (`NavigationController`) carries a 220 × 90 label with the
  name and the distance, drawn over the 3D view (AlwaysOnTop).
  - When the destination is close and up to the left, as in 01 ("Hartwell Hardware counter ·
    17 m"), the label lands on the HUD's Level 11 card.
  - The HUD is drawn above it, but the two read as one jumble.
- **Proposal:** keep the pin, but fade its label while it overlaps the HUD's left column or the
  assignment card. The ring on the ground and the trail already mark the spot that close.
- **Whose file (Executive Development, 2026-12-19):** `NavigationController` is Gameplay's.
  - Department 12 makes fix 7 to this design, in a Studio slot when Gameplay has no edit open there.
  - Gameplay reviews it.

## Order

1. **T&L's readout (1).** Independent of the rest, and it frees testers' screens at once.
2. **The text fixes (2 and 3) and the label (7).** Small. They can share one Studio turn, once
   Gameplay has no `HudController` or `NavigationController` edit open.
3. **The clock (6), once Julie chooses.** Small, in the same turn as 2 if it's decided by then.
4. **The badge (5).** The test first, then the missed-call rule and decision 5's display (already
   approved).
5. **The call history (4).** The biggest. It waits for the Grind Line module split.

## The uncommitted files

- Department 12's 12 files from slot 4a (the phone kit and the Wallet name) are in Studio and
  uncommitted, waiting for Julie.
- **Fixes 2, 4, 5 and 6 change `PhoneController`,** one of those 12 (its only change so far is the
  home widget's "WALLET" label). They would go on top of that edit.
- **Fixes 1 (`DriveTestController`), 3 (`HudController`) and 7 (`NavigationController`) aren't among
  the 12.**
- **Fix 4** uses the five kit modules and adds a new module. It doesn't change them unless a
  component is missing.
- Committing the 12 first gives the fixes a clean base. Otherwise they stack on uncommitted work,
  which is workable but harder to review.

No publication without Julie's approval.
