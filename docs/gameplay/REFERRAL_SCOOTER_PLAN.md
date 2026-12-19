# Referral-Exclusive Electric Scooter: coordination plan

Executive Development, 2026-12-19. **Status: Proposed for Julie's review.** Julie's confirmed decisions
(section 1) are final. Everything in sections 4 onwards is a proposal until Julie approves it.

**For:** the public launch, not the January 8 private playtest. Nothing here may delay January 8
(section 2).

---

## 1. Julie's confirmed decisions (2026-12-19)

| # | Decision |
|---|---|
| C1 | A **stand-up electric kick scooter**, not a Vespa or a moped |
| C2 | **Available from Level 1** |
| C3 | **Top speed 28 studs per second** |
| C4 | **Earned only through 10 successful friend referrals** |
| C5 | **Can't be bought** with in-game cash or Robux |
| C6 | It's for the **public launch**, and **must not delay the January 8** Level 30 milestone |

**Further decisions (Julie, 2026-12-19, after the departments' estimates):**

| # | Decision |
|---|---|
| C7 | **P14 approved:** live 3D colour previews in the Garage, with the extra half day. Where practical, the preview is built to be **reusable for future vehicles** |
| C8 | **No jumping**, like the bike (part of P5) |
| C9 | **The existing vehicle paint library** for its colours (part of P7) |
| C10 | **Three generated design concepts** (Scooter A, B and C) for Julie to choose from (part of P7) |
| C11 | **Gameplay's seven-day estimate** approved |
| C12 | **Cross-server referral tracking, the referral analytics and the test-only commands** (Grind Line Test only) approved |
| C13 | **The Creator Hub data-deletion registration** goes on the mandatory pre-launch checklist (MASTER_DEVELOPMENT_ROADMAP.md section 12) |
| C14 | **The main save's failure is tested after all.** Earned referral credits and scooter ownership must never be permanently lost or duplicated if a player's main save fails. QA and Gameplay agree the failure and recovery tests in the January 9–12 spec |
| C15 | **No more scooter discussions before January 9**, unless a critical dependency comes up. Marketing & Monetization may carry on planning and its monetization audit, without changing the game or any existing product |

| C16 | **The scooter's planning milestone is closed until January 9** (Julie, 2026-12-19) |
| C17 | **The referral campaign stays inactive until Roblox's referral system is eligible and operational** (this settles Marketing's D1 in favour of option A). **The actual platform requirements are confirmed before launch** (a pre-launch checklist item) |

The rest of P1–P13 is still open, for Julie by January 9.

---

## 2. Protecting January 8

- **Before January 9:** no department builds the scooter or puts any of it into Studio or `src/`.
  The January 8 build carries none of it, so it has no partly finished work (one of the
  publication conditions).
- **The one exception:** Transportation & Logistics may write its scooter spec on disk in late
  December, once the new sedan and SUV are done. That uses no Studio time and touches nothing in
  the game. It also starts no other department's work.
- **Studio time:** every scooter Studio turn is booked after the January 8 playtest, in
  `next-coordinated-save.md`, like any other work.

---

## 3. What the game already has (checked 2026-12-19)

**The Cruiser Bicycle, today's only ridden vehicle** (`Config/Vehicles`, `Config/Items`):
- It costs $300, from Level 5, at Spoke & Pedal and in Shopping.
- It goes **26 studs a second**. The anti-cheat's limit for it is 30: its speed plus the standard
  margin of 4. Walking's limit is 24.
- **How it's ridden:** it's a "Carried" vehicle, fixed to the rider, and the server sets the
  speed. It's the same on every device. The config already names "a scooter" as the next vehicle
  of this kind.
- **Jobs:** the rider gets off for dog walks and mowing, and rides deliveries all the way.
- **Cargo:** two cargo accessories (front basket, rear rack) fit only the bike.

**Inviting friends:**
- The phone's People app already has an invite button (Roblox's game-invite prompt).
- The server's `InviteService` handles invitations between players in the same server (events).
  It doesn't track friends who join the game, so **referral tracking is new work.**

**Roblox's friend referral system** (Roblox's docs, updated 2026-12-18):
- When someone joins through a player's invite or referral link, the game is told who invited
  them (`GetJoinData().ReferredByPlayerId`).
- **The invitee:** they don't have to be the inviter's Roblox friend yet. The link never expires.
- **The reward banner:** Creator Hub can show one at the top of the invite screen, with an
  optional "rewards per inviter" limit.
- **Only public games can use it:** a game must have been **live for at least one day**. So it
  can't be fully tested in the private Grind Line Test, and Studio can't produce a referred join
  at all (risk R1).
- **Roblox's abuse advice:** reward each invitee once, add a cooldown, and watch for unusual
  activity.

**Saved data:** Roblox's right-to-be-forgotten tool can delete a player's data automatically only
from data store keys named after their user id (for example `User_12345`). The scooter's records
should follow that pattern (proposal P11).

---

## 4. Proposed details that need Julie's approval

Each has a recommendation. None changes Levels 1–30, pay or prices.

| # | Question | Recommendation |
|---|---|---|
| P1 | **What counts as a "successful referral"?** | A player who has **never played The Grind Line before** joins through your invite or referral link and **reaches Level 4** (about 15–20 minutes of real play; Gameplay to confirm). Just sending invites, or a friend who only joins, doesn't count |
| P2 | **How often one friend counts** | **Once, ever.** A friend who comes back, joins again or plays on another device doesn't count again |
| P3 | **Safeguards against fake accounts** | Count at most **3 referrals a day** for each player (10 still takes at least 4 days). No account-age rule, because real new friends often make new accounts. Executive Development reviews unusual numbers after launch |
| P4 | **If you're offline when your friend reaches Level 4** | It counts anyway. Your phone shows it the next time you join, with progress like "7 of 10" |
| P5 | **How it rides** | Like the bike: stand on it, the server sets the speed. Speed **28** (C3), anti-cheat limit **32** (28 + the standard 4). Same on-foot rules for jobs as the bike. **No jumping**, like the bike. **No cargo accessories**, so the bike stays the better choice for multi-package routes |
| P6 | **Owning it** | Yours **for good**: it can't be sold, traded, gifted or lost, and there's one per player. It's kept in the Garage and taken out like the bike |
| P7 | **Its look and colours** | The vehicle library's standard: **three generated candidates (Scooter A, B and C)**, original designs with a sleek deck, a tall stem and front and rear lights, and Julie picks one from the pictures. **4 colours**, free to change in the Garage, taken from the library's own paint list (White, Silver, Charcoal, Red, Burgundy, Blue, Green) |
| P8 | **Its name** | **"Electric Scooter"** (plain, like "Cruiser Bicycle"). Its id is `ElectricScooter` in both `Config/Vehicles` and `Config/Items`, like the bike's |
| P9 | **Where players see it before they've earned it** | In the **Garage**, as a locked card with progress ("Invite friends: 3 of 10"), and in Shopping's Vehicles tab marked **"Referral reward · not for sale"**, with an Invite button. Never a price |
| P10 | **A welcome gift for the invited friend** | **None at launch**, to keep the economy as it is. The friend sees a "You joined with [display name]" welcome. (Roblox suggests rewarding both sides; Julie can add one later) |
| P11 | **What's saved** | Each invited player's own record notes that they came through a referral and whether it has counted. The inviter's record holds only their count. Both records are keyed by the player's own user id (`User_{UserId}`, like the leaderboards), so the right-to-be-forgotten tool works. **Julie's Creator Hub step:** that tool (a beta) only deletes keys matching a template Julie registers in Data Stores Manager → RTBF Deletion. She registers `User_{UserId}` and the main save's `Player_{UserId}` before the public launch |
| P12 | **The invite message and banner** (Marketing & Monetization) | Banner: "Invite 10 friends, ride free: earn the Electric Scooter". Friend's notification: "{displayName} wants you to start your grind in {experienceName}!" (wording for Julie's approval) |
| P14 | **Choosing a colour in the Garage** | **Decided (C7): a live 3D preview**, half a day more, reusable for future vehicles where practical |
| P13 | **Measuring it** | Count invites sent, friends who join, friends who reach Level 4, and scooters earned (Roblox's analytics), so Julie can see whether it works |

**Effects of the confirmed decisions, for Julie's awareness (not proposals to change them):**
- **It's the fastest way around for new players.** At 28 it's faster than the bike (26), which
  costs $300 at Level 5. A player who earns the scooter early will likely never buy the bike.
  Proposal P5 keeps the bike useful for deliveries.
- **Earnings:** players get to jobs about 8% faster than on the bike, and faster still than on
  foot at Levels 1–4. Gameplay checks the effect on earnings per hour. Pay is fixed per job (the
  travel allowance was removed on 2026-12-19), so faster travel only means more jobs an hour.

---

## 5. Department assignments

| Department | What it delivers | Needs first | Estimate |
|---|---|---|---|
| **03 Transportation & Logistics** | The scooter spec. The model in the vehicle library: deck, stem, handlebar, two wheels, lights and paintable surfaces, kept light. The `Config/Vehicles` entry ("Carried", standing rider, speed 28, limit 32). Standing ride and stopped poses, and an electric hum. Fit checks: parking, doors, ramps, the phone's controls | Julie's approval of P5–P8 and the pictures | **5 working days** (spec ½; model 2, including the three candidates; ride, poses and sound 1½; checks 1). T&L's notes: the rider's pose is bicycle-only today, so a standing rider is a new branch beside the bike's, which stays as it is. If the pose needs more tuning on phones, it takes 2 days and the checks ½ |
| **04 Gameplay Development** | The referral rules on the server: reading who invited each new player, the Level 4 check, once per friend, 3 a day, credit while offline. The saved records (P11). Granting the scooter at 10. A test switch for Grind Line Test only (what it must do is below the table). Lune tests | Julie's approval of P1–P4, P6, P10 and P11; T&L's vehicle id (`ElectricScooter`) | **7 working days** (Gameplay's estimate, 2026-12-19). The first 5: spec ½; referral rules and saving 2; the reward 1; test switch and tests 1; fixes ½. The sixth day covers: crediting an inviter who's online on another server (the game has no messages between servers today) ½; the P13 analytics events ½; a server check that it can never be bought, and the friend's "joined with" name, under ½. The seventh day is QA's test switch: tester-only chat commands that work only in Grind Line Test and only for listed testers; a Lune test proving it does nothing anywhere else; and the forced save failure, built into the referral records' writer (the main save's failure is now covered too, C14: QA and Gameplay agree the tests in the January 9–12 spec, and Gameplay says if it adds time) |
| **12 UI/UX & Phone** | Garage: the locked card with progress, then the owned scooter and its colours. Shopping: "Referral reward · not for sale" with an Invite button. People: the Invite button using the approved message. The "Scooter earned" card and the friend's welcome card. Every screen on phones | Gameplay's field names; Marketing's wording; T&L's pictures | **3½ working days** (with the live 3D preview, C7; Department 12's estimate, 2026-12-19) |
| **Marketing & Monetization** (no session; message below) | Banner text and image. The notification string. The store page's mention. Launch posts. A check that nothing suggests the scooter can be bought. The analytics funnel (P13) with Gameplay | Julie's approval of P12 | **2 working days**, plus about 30 minutes of Julie's Creator Hub steps |
| **09 Quality Assurance** | The test plan. A Studio pass with the test switch. A two-player pass in Grind Line Test, covering every phone screen state. A retest after fixes. The first real referral checked on launch day | Everything above; movement validation, for the speed-limit check | **3½ working days** (plan ½; Studio 1; Grind Line Test 1; retest ½; launch day ½; QA's estimate, 2026-12-19) |
| **00 Executive Development** | Coordination, Studio turns, saves, the publication with the switch on at launch, and the roadmap | — | **1 working day** spread across the work |

**What Gameplay's test switch must do** (QA, 2026-12-19). Without these, 10 friends can't be tested:
1. Fake a referred join, and credit that friend's Level 4 straight away. Grind Line Test has no
   developer panel, so otherwise each friend takes 15–20 minutes of real play.
2. Move the day for the 3-a-day limit, so one pass doesn't spread over two calendar days.
3. Make a save fail on purpose (R7). Studio can't save, so this is the only way to test it.
4. Set an inviter's count (for example to 9), so the grant at 10 and every "N of 10" screen can
   be reached quickly.

It works in Grind Line Test only, never in the live game.

**What Gameplay's field names must cover** (Department 12, 2026-12-19):
- the player's referral count, and the goal (10);
- whether the scooter is earned;
- the chosen colour, saved by the server (the phone only asks for a change);
- the invited friend's "joined with" display name;
- a way to mark the Shopping item as a reward with no price. **Gameplay adds it; Department 12
  only shows it** (agreed 2026-12-19). It's a third `currency` value in `Config/Items`, "Referral",
  beside "Cash" and "Robux", with `Items.priceText` showing "Referral reward · not for sale". It has
  to be Gameplay's because today a price of 0 means free and owned by everyone, and the purchase
  path must refuse it.

Gameplay and Department 12 fix the names in the January 9–12 spec. The colour is new: the bike has
none today.

**Total:** about **22 working days** of work. With work running side by side, it's about
**3 weeks** from start to Julie's final approval.

---

## 6. Implementation sequence (proposed)

| When | What | Who |
|---|---|---|
| Any time **by January 9** | Julie decides P1–P13 (no department needs them sooner) | Julie |
| Late December, optional | The scooter spec and three written looks, on disk only, after the sedan and SUV (generating pictures needs Studio) | T&L |
| **Jan 9–12** | T&L's first scooter Studio turn generates candidates A, B and C, and Julie picks one. The specs: the referral rules and field names (Gameplay), the screens (Department 12), the wording (Marketing), the test plan (QA) | All five |
| Jan 12–16 | The model and ride (T&L) and the referral rules (Gameplay, written and tested off Studio first), in parallel | T&L, Gameplay |
| Jan 16–21 | The phone screens (Department 12), once Gameplay's field names are fixed. Marketing's banner and texts | Department 12, Marketing |
| Jan 21–23 | Everything together in Grind Line Test with the test switch; QA's Studio and two-player passes | QA, all |
| About Jan 26 | Julie's approval: the look, the ride, the screens | Julie |
| **Public launch** | The scooter ships switched on. **One day after the game goes public**, Julie publishes the reward banner in Creator Hub, and QA checks the first real referral | Executive Development, Julie, QA |

**Where it fits:** January is also when Levels 13–30 and Cedarbrook are built for the Level 30
launch. The scooter takes about a week of each of T&L's and Gameplay's time. If Levels 13–30 run
late, Executive Development moves the scooter's build later, never the levels. The launch date
isn't set, so the scooter only has to be ready by then.

---

## 7. Dependencies

1. **Julie's approvals** of P1–P13 come before the specs (January 9).
2. **T&L's vehicle id and pictures** come before Gameplay's reward and Department 12's Garage card.
3. **Gameplay's field names** come before Department 12's screens (same rule as D1–D5: frozen once
   agreed).
4. **Marketing's approved wording** comes before Department 12's invite message and the banner.
5. **Movement validation** (the security work before launch) includes the scooter's limit of 32.
   QA's speed-limit check waits for it.
6. **Saved progress past Level 10**, and saving in the published game, must already work.
7. **A public game, live for a day**, comes before the referral system can work at all (R1).

---

## 8. Risks

| # | Risk | What reduces it |
|---|---|---|
| R1 | **It can't be tested end to end before launch.** Roblox only gives referral data in a public game that's been live a day, and Studio can't produce it | Gameplay's test switch fakes a referred join in Grind Line Test only. QA checks the real thing on launch day, with Julie and a friend |
| R2 | **Fake accounts** made to earn the scooter | Level 4 for each friend, once per friend, 3 a day, the counts watched after launch (P1–P3) |
| R3 | **It undercuts the bike** (faster, earlier, free) | No cargo (P5). Gameplay checks the effect on earnings |
| R4 | **January is full** with Levels 13–30 and Cedarbrook | The scooter moves later, never the levels. About a week of T&L's and Gameplay's time each |
| R5 | **Marketing & Monetization has no session** | Julie forwards its message (below), or Executive Development starts a session if she prefers |
| R6 | **Roblox's banner must describe the reward accurately** | Marketing's wording matches the approved rules exactly; Executive Development checks before Julie publishes it |
| R7 | **Saved data errors** could lose or duplicate a player's credits or the scooter | Counts are saved with retries and never reset by a failed load. Both the referral records and the main save are tested failing (C14), with recovery checked |

---

## 9. Messages to departments

**Delivered by Executive Development on 2026-12-19** (each asked to acknowledge in one line):
- **Acknowledged:**
  - Transportation & Logistics: 5 days;
  - UI/UX & Phone: 3 days, or 3½ with a live colour preview;
  - Quality Assurance: 3½ days;
  - Gameplay Development: 7 days.

**Marketing & Monetization:** Julie had Executive Development start its session on 2026-12-19, with
the message below as its first assignment.
- **Its drafts are done:** `docs/gameplay/REFERRAL_SCOOTER_MARKETING.md` (commit eb3c3a2). Estimate
  2 days; ½ done, 1½ from January 9.
- **Its decisions for Julie:**
  - **D1–D3 by January 9:**
    - the referral screens switch on with the banner, the day after launch, because day-one
      invites may not count;
    - no Robux product for the scooter;
    - "ride free" dropped from P12.
  - **D4–D5 by January 12.**
  - **D6–D7 by January 21.**
  - **D8 about January 26.**
- **Julie's Creator Hub time:** about 40 minutes, in three sittings.

**For Julie to forward to Marketing & Monetization** (no session exists):

> **From Executive Development: the Referral-Exclusive Electric Scooter.** Julie's confirmed
> decisions:
> - a stand-up electric kick scooter (not a Vespa or a moped);
> - available from Level 1, top speed 28 studs per second;
> - earned only through 10 successful friend referrals;
> - never sold for cash or Robux;
> - for the public launch.
>
> The plan is `docs/gameplay/REFERRAL_SCOOTER_PLAN.md` in the repo.
>
> **Your part (about 2 working days, starting January 9 at the earliest):**
> 1. The reward banner's name, description and image for Creator Hub (Engagement → Referral
>    Rewards).
> 2. The invite notification string (it must include {experienceName}).
> 3. A line for the store page.
> 4. Launch-post wording.
> 5. A check that nothing anywhere suggests the scooter can be bought.
> 6. With Gameplay, the analytics funnel: invites sent, friends who join, friends who reach
>    Level 4, scooters earned.
>
> The proposed wording in the plan (P12) is a starting point and needs Julie's approval. Julie
> publishes the banner herself, one day after the game goes public, because Roblox requires the
> game to have been live for a day.
>
> **Don't** make Roblox products, change prices or touch Studio. Please reply to Executive
> Development with your estimate and any questions.
