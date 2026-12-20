# Level 11 playtest: the consolidated response (2026-12-19, late)

**For:** Julie, from Executive Development, answering her Level 11 mobile playtest report on
version 94 and her notes after it.

**From:** Gameplay, QA, UI/UX & Phone, T&L and World.

**Nothing in the game has changed,** except one restoration in Studio: the Commerce Park sidewalk,
section 9. Nothing is published. Everything under "Decisions" is a recommendation for her.

**The departments' own documents:**
- Gameplay: [LEVEL_11_CALL_VARIETY.md](../gameplay/LEVEL_11_CALL_VARIETY.md)
- QA: [CALL_SELECTION_SIMULATION.md](../gameplay/CALL_SELECTION_SIMULATION.md), with the full
  figures in [call-sim/RESULTS_V94.md](../gameplay/call-sim/RESULTS_V94.md)
- UI/UX & Phone: [PHONE_L11_PLAYTEST_FINDINGS.md](../gameplay/PHONE_L11_PLAYTEST_FINDINGS.md)

Her screenshots are in captures/level-11-playtest-2026-12-19/, kept out of git.

**Decided by Julie (2026-12-19, late): "approve all. staff entrance works better and yes we have
agreed to the new phone design."**
- L1–L4 and L6–L11 approved as recommended.
- L5: **the staff entrance**, not the bench.
- The new phone design: agreed.
- **New, her decisions:**
  - icon packs for sale at 20 Robux; she uploads their art;
  - the Robux wallpapers go from 5 to 10 Robux.
  - **Icon packs, her prices (2026-12-20)**, replacing "20 robux". All 13 are available from Level 1. Her art is in assets/Icon Packs/, one 4 × 3 sheet per pack.
    - Free: Sugar Pop, Retro Remix, Wild Terrain.
    - Game cash: Coastal Escape $300, Botanical Bliss $300, Street Edition $400, Pixel Overdrive $500, Turbo X $750.
    - Robux: Neon Nights 10, Cosmic Dreams 10, Midnight Carbon 10, Rose Gold Society 15, Royal Prestige 20.
    - Julie renamed Champagne Society to **Rose Gold Society** on 2026-12-20, keeping its artwork and its price of 15 Robux, because Roblox's text filter hides the word "Champagne".
  - **Decided (2026-12-20): the Robux wallpapers go to 10 Robux** ("Change to 10"), all 27 of them, in UI/UX & Phone's window (slot 11).
- Her answer to question 2: "there is no one else playing but myself". Her save is the one suspect
  left for Mrs. Bennett's silence. Question 1, the Messages check, is still open.
- **The balance with Preferred Work or a course (R11p), decided 2026-12-20: "Yes, call more".** With Preferred Work or a course on, the customers who do that work may call more than twice their district's average (with Preferred Work Landscaping, Mr. Collins about 6.75×). With neither on, the twice-the-average limit in L1 stays. How it's built (8c9c71a, nothing new): in the focused calls the customers who do that work are still balanced among themselves, so they call more together, but no single one takes them all.

## 1. How many Level 11 Westbridge jobs are playable: 8

- **The 8 jobs:** 7 customers at 7 businesses, one job each, except Mrs. Bennett, who has two (the
  Town Hall lawn and the Town Hall documents run).
  - Mr. Ortiz: frontage leaves.
  - Mrs. Becker: storefront windows.
  - Mr. Sawyer: yard cleanup.
  - Mr. Hayes: warehouse sweep.
  - Mr. Dawson: forecourt wash.
  - Mr. Delgado: exterior detail.
- **What they need:** no equipment, vehicle or qualification. All 8 have job sites, checked in
  Studio, and every built job is connected to calls.
- **The "about 180":**
  - 17 built Westbridge jobs: 8 at Level 11 and 9 at Level 12, which wait for Level 12;
  - the expansion inventory's 151, none of it built;
  - 6 more if the Enterprise Center is included.

  That makes 174, of which 8 can ring at Level 11.
- **In her session:** she did 11 Westbridge jobs from 5 different ones, not 9 from 4. The
  screenshots show two more: Mr. Ortiz's leaves, $315 each, his normal Level 11 job.

## 2. Why Maplewood dominated

**A job type is picked first, every type with the same chance.**
- At Level 11 the six-level window (Levels 6–11) holds 11 Maplewood job types and 8 Westbridge
  ones.
- So the code gives Westbridge about **42%** of calls once every customer is met (QA: 40–48%
  across the 1,000-call profiles).
- Where the player stands has **no effect**: QA's runs started in either district were identical,
  call for call.

**Westbridge opens slowly.**
- Each customer calls only after their introduction message.
- The first Westbridge call comes at about 13 minutes, and the last customer is met at about 31.
- She declined quickly, so her ~50 calls took about 80 minutes instead of about 3 hours. A bigger
  part of them came before Westbridge was fully open.

**Mr. Collins and Mrs. Foster take about 28% of all Level 11 calls.**
- They're Maplewood's only Level 6 customers, so for five job types they're the only Maplewood
  callers left.
- Declining them only skips them for the very next call. Declining in general changes nothing:
  the pick counts calls offered, not answered.

**Her 22% is low but explained by chance, with one exception: Mrs. Bennett never rang.**
- Played her way, that happens in under 1% of sessions.
- Her calls work in Studio, so the cause is either:
  - her save, if it met some Westbridge customers in an earlier version, in another order;
  - another player on her server holding Town Hall.
- Two questions for her, below.

## 3. Why jobs repeated

- **The pick remembers only the last 2 jobs and the last caller.** It never looks at finished
  jobs, declines, businesses or the kind of work.
- **With 8 jobs, repeats can't be avoided.** In 50 calls each Westbridge job comes about 2.6
  times today, and about 4.4 times at a 70% Westbridge share.
- **Rules alone can't give the variety she wants.** It needs more built jobs: the expansion's
  Wave A first.

## 4. Recommended corrections

**A. The call rules (Gameplay):**
- **Her split, as the starting figures:** Maplewood 30% and Westbridge 70% at Levels 11–12.
  - The district is chosen first, and a call is never blocked.
  - **A ramp:** until 4 Westbridge jobs can ring, Westbridge's share is 70% × the jobs it has ÷ 4.
    Otherwise the first customer introduced would get 70% of all calls.
- **Rotation:**
  - never the same assignment twice in a row;
  - the last 6 offers weighted down;
  - a job finished this session at a quarter of its chance for the next 8 calls;
  - jobs never done at double the chance;
  - recent customers and kinds of work at half.
- **A customer balance:** no customer above twice their district's average chance. Mr. Collins
  drops from about 18% of calls to about 5%.
- **Unchanged:** callbacks, Preferred Work, the window and the delivery cap.
- **Gameplay's prototype:** 70% Westbridge in steady play, and all 8 jobs ring in a 50-call
  session.

**B. The first Level 11 call (her direction): Mrs. Bennett's Town Hall Documents run.**
- **The job:** papers from the Community Center's lobby to Town Hall, $250 and 100 XP. It already
  exists, and its route works.
- **The order:**
  - the Level 11 welcome is sent the moment a player reaches Level 11;
  - Mrs. Bennett's introduction follows 30 seconds later, moved to the front;
  - her run is the next call, never during a job;
  - calls wait at most 60 seconds for her.
- **If declined or missed:** it can be called back, and it comes back once after two other calls.
  After a second decline it joins the rotation at twice the chance.
- **Players already partway through Level 11,** her own save included: they get it first in their
  next session until it's done. It reads the existing job record, so it needs no new save field.
- **Pay, XP and the unlock:** unchanged.

**C. Real variety: build the expansion (Gameplay, with World).**
1. The rules (A and B).
2. The groundwork: several work areas at one address.
3. **Wave A:** 27 assignments at today's 7 businesses, about 4 times today's Level 11 work, with
   no new customers. Each job's pay and XP come to her once it's timed.
4. **Wave B,** after her answers to A1 and A4 in the approval request. The 7 new customers'
   portraits are ready.
5. **Wave C,** after the vehicle safety rule (with T&L).

The expansion plan's "shared chance per kind of work" rule is replaced by A's rules. Left as it
was, it would hold Westbridge down.

**D. Navigation (Gameplay; World for Junction):**
- **The straight yellow line** appears when the route planner finds no way to the pin. It isn't
  chance.
- **At Junction:**
  - A player can get in only through the office lobby. A gap at the parcel counter's east end, 3.2
    studs wide as built, leads into the hall.
  - The lobby bench stands 0.4 from the counter, which narrows the gap to about 1.8. A player
    squeezes through, but the planner can't.
  - **World recommends moving the bench about 2 studs:** no architecture changes. The alternative
    is a new "STAFF ENTRANCE" doorway in the south wall. The picture is
    captures/junction/south-face-staff-entrance-proposal.jpg.
  - Gameplay re-runs the route check after either.
- **Hartwell Hardware (screenshot 01)** didn't reproduce. So the next straight line explains
  itself, the guide's state would show on the testers' driving readout ("route: none").
- **Leading inside:**
  - the card names the work on the way ("121 m · Junction Freight & Parcel · a floor sweep,
    inside");
  - an entrance step, like upstairs apartments already have;
  - arrival counts once the player is on the floor;
  - the guide points to the nearest dirt when none is close, as windows do for missed glass.

**E. The screen and the phone (UI/UX & Phone; T&L for the readout):**
- **The grey diagnostics bar** is T&L's driving test readout. Testers see it all the time.
  - It would show only while seated in a vehicle.
  - It would sit in a thin strip at the bottom, under the driving controls.
  - Nothing would show on foot or on the bike, and it would never cover the assignment panel.
  - Driving tests keep working.
- **Mr. Sawyer's business line** wraps to two lines instead of spilling past both edges.
- **Assignment instructions:** the step wraps, the distance comes first so it's never cut off, and
  the tip goes on a smaller second line.
- **The pin's floating label** fades while it overlaps the Level card.
- **The badge:** the 14 was unread messages (a thank-you after each job, the Westbridge
  introductions) and unlock badges, not calls. Declined calls never count.
  - Her approved rule from December 18 comes in: numbers for things waiting, a dot for new
    unlocks, "9+" above nine.
  - A 50-call test checks every count.
- **The phone's clock:** it shows the game world's time, which never moves, so it always read
  3:36. Her choice, below.
- **Call history:**
  - one row per customer, with the portrait, the latest job and place, "3 calls" and the latest
    result;
  - one Call back per customer;
  - All and Missed tabs.

  It's built with the phone's new groundwork, because Grind Line moves into its own module.
  Today a "Done" row shows the job's base pay, not what was earned (a $250 sweep with a $50 tip
  reads $250). The new rows can show the amount actually paid.

## 5. What it changes beyond the calls

- **Saves:** no new save field. "Never done" reads the existing job record, and the rest is kept
  only for the play session.
- **Pay, XP, unlocks, levels:** unchanged. Wave A's new jobs bring their own pay and XP to her.
- **Performance:** no measurable cost.
- **Existing customers:** Maplewood keeps about 30% of calls at Levels 11–12, and every Maplewood
  job that can ring still rings. Mr. Collins and Mrs. Foster ring less.
- **Customer availability:** only the first-call rule changes when a customer becomes available
  (Mrs. Bennett first). It's her own direction, so it's hers to approve.
- **Phone redesign:** the playtest fixes put the new look about 2–2.5 UI/UX & Phone work sessions
  later.

## 6. Who does what, in order

Sizes are in work sessions; no calendar dates, as she runs milestones by completion.

| # | Piece | Who | Size |
|---|---|---|---|
| 1 | The readout: only in a vehicle, at the bottom | T&L | small |
| 2 | The Junction bench, then the route re-check | World, then Gameplay | small |
| 3 | The call rules, the first call and leading inside | Gameplay | about 1, plus a Studio turn |
| 4 | Business line, instructions, pin label, badge test, clock | UI/UX & Phone (Gameplay reviews the card and pin) | 1–1.5, one Studio turn |
| 5 | Before and after on piece 3's commit (R1–R12) | QA | 1 |
| 6 | The save, then her publication to Grind Line Test | Executive Development, then Julie | — |
| 7 | The groundwork and Wave A (27 assignments) | Gameplay with World | several |
| 8 | Call history, with the phone's groundwork; then the new home screen and icons | UI/UX & Phone | 2.5–3.5, then 3–4 |
| 9 | Wave B (after A1 and A4) and Wave C (after the vehicle rule) | Gameplay, with T&L | several |

## 7. QA's results and the next phone playtest

**On version 94:** the figures in sections 2 and 3 are QA's. They come from about 1,000 calls for
each of 13 player profiles, plus 2,000 runs each of seven 50-call sessions, two of them played her
way.

**Before QA asks her for another phone playtest, the build must pass in simulation:**
- R1: every built job rings.
- R2: Westbridge's share is within 5 points of the share she approves.
- R3: every Westbridge job rings in at least 9 of 10 fifty-call sessions.
- R4: almost no back-to-back repeats.
- R5: Maplewood keeps its share.
- R6: no profile is left out.
- R7: declining can't game it.
- R8: location, as she decides.
- R9: a new Level 11 player meets every Westbridge customer within 35 minutes.
- R10: clean runs.
- R11: no customer above the share she approves.
- R12: every Westbridge customer calls in at least 9 of 10 sessions.

**On her phone:**
- note the time she reaches Level 11;
- stay on duty, with no Preferred Work or course;
- answer as she normally would;
- note each call (customer, business, job, and her answer) and the time of each introduction in
  Messages.

QA compares her notes with the simulation's range for that build.

**Recommended:** a short phone check after pieces 1–6, to confirm the share, the first call and
the screen fixes. Then the long playtest after Wave A, since with 8 jobs each will still come
round about 4 times in 50 calls.

## 8. The roadmap

- **Level 11 acceptance** now rests on two things: the call rules, and Wave A built.
  - Wave A becomes Gameplay's main work after the rules.
  - Wave B and Wave C follow as before.
- **The phone's new look** comes about 2–2.5 UI/UX & Phone sessions later, for the playtest fixes.
- **World's Harvest Foods carton redraw** waits behind the Junction bench, a small turn.
- **Nothing else moves.**

## 9. Already done

- **The sidewalk and bike lane in front of the Commerce Park sign** are restored in Studio by
  World. The plan always had them, so no decision was needed.
  - The cause: the builder cut both sides of Gateway Drive where the Service Road joins, but the
    Service Road only joins from the north.
  - T&L agreed first.
  - Pictures: captures/commerce-park/gateway-sign-before.jpg and -after.jpg.
  - It goes out with the next save she publishes.

## Decisions for Julie

| # | Decision | Recommendation |
|---|---|---|
| L1 | The call rules in 4A: the 30/70 split with the ramp, the rotation and the customer balance (no customer above twice their district's average) | **Yes** |
| L2 | The first Level 11 call is Mrs. Bennett's documents run (4B), for every Level 11 player who hasn't done it yet, including players already partway through. The alternative: only players with no Westbridge job done yet | **Yes, for everyone who hasn't done it.** Her own save then gets it too, so she can see it |
| L3 | The documents run's papers are carried in a document box, not the Hartwell Hardware box it uses today | **Yes** |
| L4 | Start the groundwork and Wave A now (27 assignments at today's 7 businesses, no new customers). Each job's pay and XP come to her once timed | **Yes** |
| L5 | Junction: move the lobby bench about 2 studs, or add a new staff entrance | **Move the bench** |
| L6 | Leading inside (4D): the work named on the way, an entrance step, arrival on the floor, the nearest dirt pointed out | **Yes** |
| L7 | The driving readout only while in a vehicle, in the strip under the driving controls (4E) | **Yes** (T&L's optional on/off button isn't needed) |
| L8 | UI/UX & Phone's fixes: the business line, instructions, pin label and badge test; call history with the phone's groundwork, showing the amount actually paid | **Yes** |
| L9 | The phone's clock: her own local time, like a real phone, or the game world's time | **Her local time** |
| L10 | Commit UI/UX & Phone's 12 waiting files: the phone kit and the Wallet name, already in Studio | **Yes.** They give the fixes a clean base |
| L11 | Before the new home screen (UI/UX & Phone's decisions 11 and 6): option A, four core apps in the dock with no repeated icons; and small sideways phones opening the bigger phone by default, with the player's own choice still winning | **Yes to both.** Picture: captures/p12-redesign-mockups/final-refinement/1-home-and-expanded.png |

**Two questions, about the save she played:**
1. In Messages, are these two introductions there?
   - Mr. Collins's about Mrs. Bennett ("Mrs. Bennett at Town Hall has papers to carry…");
   - Ms. Shah's about Mr. Delgado ("Precision Auto Spa on Motor Row gives my car its proper
     clean…").
2. Was anyone else on her server during the playtest?

**Still in the approval request:** A1 and A4, which open Wave B, with B, C, E, F, G and H.
