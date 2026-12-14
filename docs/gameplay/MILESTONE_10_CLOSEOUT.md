# Milestone 10 closeout: economy, progression and retention (2026-12-13)

- **Plan and full results:** [MILESTONE_10_PLAN.md](MILESTONE_10_PLAN.md)
- **Checklist:** Part N of [MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md)
- **Your sessions:** guide session 7 in [PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md)

**State:** **approved as development complete on 2026-12-13,** based on these results (see
"Your decisions" below).
- Studio testing with one player is done and passed.
- **The two-player Studio test passed** (N-A9, 2026-12-13, version 470, a fresh test you started):
  - Both players saw the same goals (Finish 10 assignments, Perfect on 2, 2 in a course or the
    featured skill) and the same featured skill (Animal Care), each at 0.
  - Player1's two perfect car washes counted only for Player1. Player2 stayed at 0.
  - Player2's dog walk at 90% counted only for Player2: 1 assignment and 1 featured, not Perfect.
    Its Animal Care XP was 63 (45 × 1.10 for 90% quality, then × 1.25 featured).
  - Player1 finished all three goals. Each goal was announced once, then the Sunglasses gift.
    Player2 still had 1/10, 1/2, 0/2 and no completed week.
  - Player2 opening Player1's profile saw "1 week completed"; their own showed 0.
  - This week has no event goal, so the event part wasn't repeated with two players. The
    one-player test covered it (an event counts for whoever finishes it).
  - No script errors; only the usual Studio data store notices.
  - The two-account check in the published game is still N-C6.
- Published-game and phone checks are open, as for Milestones 7–9.
- **Welcome Back** is deferred until after Westbridge. **Preferred Work** is approved and built
  (tested in Studio, version 473; see below).
- **Milestone 11** is proposed for your review in [MILESTONE_11_PLAN.md](MILESTONE_11_PLAN.md).
  It doesn't start until you approve it.

## What was built

| Phase | Commit | Place version | What |
|---|---|---|---|
| Car wash fix | 6693dc3 | 462 | Your decision: minimum time 35 → 10 s. The work finishes and pays at once. |
| 10.1 Measure real play | fd87538 | 465 | Roblox Analytics (MetricsService): cash in and out, the level funnel, onboarding, time per level, job times (total, work, wait), call answers, quits, courses, certificates, events, session length and days away. Off in Studio unless `MetricsDebug` is set. Also the economy model (`Util/EconomyModel`), which rebuilds the audit's tables from the real configs. |
| 10.2 Course focus | fd87538 | 465 | During a course, about half of offered calls are in its skill, within every existing eligibility, availability, reservation and safety rule. Other work still rings. |
| 10.3 Featured Skill of the Day | 7fde120 | 466 | One of the 7 skills each day (UTC), in rotation. +25% skill XP on finished assignments in it, no cash. Shown as a card on My Skills. |
| 10.4 Weekly Goals | 4bc553f | 468 | Three optional goals a week, counted from server events, each job once. All three: an existing shop item as a gift and a week on the profile emblem, once a week. No streaks, nothing lost. Shown as a card in the Community app. |
| 10.5 Frameworks | fd5cf48 | (no gameplay) | `Config/Economy` (the Westbridge rules, tested, read by nothing yet), [ROBUX_FRAMEWORK.md](ROBUX_FRAMEWORK.md), [SECURITY_REVIEW.md](SECURITY_REVIEW.md). |
| 10.6 Testing and closeout | (this commit) | 469 | Full regression with everything on; checklist Part N, guide session 7, the roadmap and this closeout. |

- **Automated tests:** 263 pass (257 at the end of Milestone 9).
- **Code checks:** stylua is clean; selene shows only the old Apartment warning.

## Your requirements, checked

| Requirement | Result | How |
|---|---|---|
| Option B not built; 1,345 XP to Level 10 kept | ✅ | `Levels.XP_TO_NEXT` is unchanged and tested. |
| No change to payouts, XP rewards or prices | ✅ Lune | The approved-values test still passes. The only change is the Car Wash's minimum time, your decision. |
| All progress, purchases, qualifications and achievements kept | ✅ | New save fields only (`Stats.PlaySeconds`, `LastSeenTime`, `Goals`), filled in automatically. Nothing is rewritten. |
| Measure before recommending | ✅ Studio; ⏳ published game | Analytics are in. The model corrected one of my own claims: a beginner who picks only the best-paying calls earns 9–20% more at Levels 7–10. Nothing was changed for it. |
| About 50% relevant calls during a course, within all the rules | ✅ Lune and Studio | During the course, 3 of 9 and 3 of 7 calls were car washes; without it, 0 of 7. With no eligible customer, focus falls back to other work. |
| Calls outside the profession continue | ✅ | The other half, and every call when no in-skill work is available. |
| No new Maplewood assignments for balance | ✅ | None added. |
| Featured skill: all 7, +25% skill XP, no cash, optional | ✅ Lune and Studio | 38 = 20 × 1.5 + 8; pay and XP unchanged. |
| Weekly goals: optional, cosmetic rewards from existing assets, no effect on career progress | ✅ Lune and Studio | The gift was given once and refused if bought again. A test checks RetentionService never touches cash, XP or skill XP. |
| No streaks, mandatory dailies, missed-day penalties, lost progress, rebirths, artificial waits or login cash | ✅ Lune | Tested: no streak or daily wording, an unfinished week costs nothing, and weeks and gifts are never reduced. |
| Westbridge framework: every listed entity, prices from hours of play, Maplewood money keeps its value, no caps or resets, wages tied to active work, offline income and operating costs deferred, simple accounting, several professions and businesses | ✅ Lune | `Config/Economy` and its test. No Westbridge gameplay. |
| Robux: cosmetic first, not locked; no paid randomness, Robux-locked work or required spending; nothing live | ✅ | ROBUX_FRAMEWORK.md. The server already refuses to sell a Robux item for cash. |
| Analytics → recommendations, never automatic changes | ✅ | MetricsService only logs. A test checks it never calls addCash, trySpend or changes XP. |
| Security: the speed-hack weakness documented; a movement plan before Westbridge; a duplicate-reward review; financial privacy | ✅ | SECURITY_REVIEW.md. |
| Reuse phone, achievement, notification and asset systems; no new buildings | ✅ | The Skills and Community app cards, the career toast, existing shop items as gifts, and the profile's stat rows. |

## Your decisions (2026-12-13)

1. **Milestone 10 is approved as development complete,** based on the reported results.
   - **Accepted limitation:** the two-player Studio test couldn't repeat the community-event part,
     because that week had no event goal. It stays open as N-C7 in the master checklist (and
     N-C6 in the published game).
2. **Welcome Back is deferred until after Westbridge development.** The Featured Skill and Weekly
   Goals already give optional reasons to come back. It's revisited once there's real retention
   data. The proposal stays in the plan for then.
3. **Preferred Work is approved as a simple build** that doesn't delay Westbridge:
   - an optional card in the Grind Line app, defaulting to "Any work";
   - one of the seven professional skills;
   - about **50%** of eligible calls lean to it (not the 40% I proposed);
   - an active training course comes first;
   - every existing call rule still applies, with other work when none is free;
   - free to change or remove at any time, and saved;
   - no change to pay, XP or which jobs exist;
   - built on the course-focus code.
   - **Built 2026-12-13** (see "Preferred Work" below).
4. **Movement validation** moves into the Milestone 11 proposal
   ([MILESTONE_11_PLAN.md](MILESTONE_11_PLAN.md)), with StreamingEnabled evaluated first in a safe
   copy.

## Preferred Work (built after approval, 2026-12-13)

- **Where:** a "Preferred work" card in the Grind Line app, under the duty switch. Eight buttons:
  Any work, and the seven skills.
- **How it works:** `Calls.focusFor` picks one focus. A course comes first at
  `COURSE_FOCUS_SHARE` (0.5). Otherwise the preferred skill gets `PREFERRED_WORK_SHARE` (0.5).
  `Calls.focusOffers` does the rest, as for courses. It only chooses among offers that already
  passed every call rule, and keeps every offer when either side has nothing free.
- **Saved:** `Settings.PreferredWork` ("" for any work). The server accepts only a real skill id
  or "Any". Changing it costs nothing and touches no cash, XP or stars (tested).
- **Customer Service:** every job builds it, so choosing it changes nothing. The card says so.
- **Tests:** a new Lune test checks the approved share, course priority, about 50% for each of
  the six other skills, the fallback, the save default and the Grind Line card. 264 pass.
- **Studio (version 473, one player, Level 6):**
  - Animal Care preferred: 9 of 14 calls were dog walks (about half expected; a small sample).
  - With the Automotive Care course on, still preferring Animal Care: 8 of 12 calls were car
    washes and none were dog walks, so the course came first.
  - With too few stars for any car wash customer, the course's calls fell back to other work,
    as intended.
  - An unknown value ("Hacker") was ignored. Tapping a skill and "Any work" in the app changed
    the server's setting and the card at once.
  - A new player starts on "Any work". "Property Maintenance" shows as "🔧 Maintenance" so it
    fits its button.
  - No new errors in the console.
  - Saving between sessions needs the published game (Studio doesn't save): checklist N-C8.

## Changes from the plan (for your review)

- **The cherry-picking correction (10.1).** My proposal said picking only the best calls never
  pays. The model shows a beginner gains 9–20% at Levels 7–10; everyone else gains at most 4%.
  Nothing was changed. The test now holds these limits so later changes can't make it worse.
- **Shop analytics use the shop category as the item code.** There are 115 shop items, over
  Roblox's 100-code limit, so the item id goes in a custom field instead.
- **Weekly gifts are owned, not put on.** They're the same as the Level 10 cap gift. Once the
  six-piece track is done, a finished week adds only to the emblem.
- **The weekly goal emblem is public,** like achievements. It shows only the number of weeks.

## Still open (kept in the master checklist and the testing guide)

- **N-C1 to N-C6:**
  - analytics in Creator Hub;
  - the feel of course focus;
  - the featured card after midnight UTC;
  - weekly goals across rejoining and a Monday reset;
  - phone readability;
  - two accounts.
- Earlier milestones' published-game, persistence and physical-device checks (Parts K, L-C and M-C,
  and 7B) are unchanged and still open.

## Known limitations

- Analytics data only appears for the published game, a day or so after play.
- The Featured Skill and Weekly Goals change at 00:00 UTC, which is evening in the Americas.
- Weekly goals are the same for everyone; there's no personal choice of goals.
- Delivery-time and travel speed rely on client movement until the Milestone 11 movement work. The
  impact is mainly more jobs an hour for a cheater (SECURITY_REVIEW.md).
- The economic framework's numbers are starting points. They're set from real play when Westbridge
  is designed.
