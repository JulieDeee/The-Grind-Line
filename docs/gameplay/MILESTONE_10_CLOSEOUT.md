# Milestone 10 closeout: economy, progression and retention (2026-12-13)

- **Plan and full results:** [MILESTONE_10_PLAN.md](MILESTONE_10_PLAN.md)
- **Checklist:** Part N of [MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md)
- **Your sessions:** guide session 7 in [PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md)

**State:** development complete, **awaiting your review.**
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
- **Two features wait for your approval** and aren't built:
  - Welcome Back;
  - Preferred Work.
- Milestone 11 doesn't start until you approve this closeout.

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

## Decisions for you

1. **Approve this closeout,** so Milestone 11 can start.
2. **Welcome Back** (proposal in the plan):
   - who gets it: players away 3 or more days;
   - the bonus: +25% regular XP on the next 5 finished assignments;
   - no timer, at most once in 7 days;
   - not on leaderboards;
   - about 2–3 hours to build.
3. **Preferred Work** (estimate in the plan):
   - an optional Career-tab setting, changeable at any time;
   - about 40% of calls in the chosen skill;
   - a course takes priority;
   - about 3–4 hours to build.
4. **Movement validation for Milestone 11.** I recommend Roblox's Server Authority. **It turns on
   StreamingEnabled**, which needs your approval; the fallback is server-side speed checks.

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
