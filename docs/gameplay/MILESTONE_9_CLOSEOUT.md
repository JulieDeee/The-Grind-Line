# Milestone 9 closeout: professional skills and career foundation (2026-12-13)

Plan: [MILESTONE_9_PLAN.md](MILESTONE_9_PLAN.md). Checklist: Part M of
[MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md). Your sessions: guide session 6 in
[PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md).

**State:** development complete and approved 2026-12-13, with the changes below accepted.
Studio testing with one and two players is done and passed. The accepted limitation: in the
two-player test the wall was checked on the server and on Player1's screen, not on Player2's
screen; that check is M-C4. Published-game and phone checks are open (below), as for Milestones 7, 7A, 7B
and 8. Milestone 10 is proposed in
[MILESTONE_10_PLAN.md](MILESTONE_10_PLAN.md) and doesn't start until you approve it.

## What was built

| Phase | Commit | Place version | What |
|---|---|---|---|
| 9.1 Skill levels | 723f5ad | 453 | Levels 1 to 10 for the seven skills from the XP already saved (nothing reset), level-up toasts, level pills and bars in the Skills app, levels on profiles, two achievements. Recognition only. Also "Not this time" for busy players. |
| 9.2 Training Center | 6fc20af | 456 | Free courses at the Community Center's north wing desk: the next 3 jobs in the skill at 85% or better. One at a time, never blocks other jobs, kept between sessions, can be dropped. |
| 9.3 Certification Office | 0ef3775 | 458 | Permanent, free certificates at the south wing desk (level 5, the course, 90% average over at least 5 rated jobs); the certificate wall; certificates on profiles; two achievements. |
| 9.4 Career guidance | b5e1ed7 | 459 | "Your next steps" in the Skills app from the player's own record; the Later card; the reusable center architecture documented. |
| 9.5 Testing and closeout | (this commit) | 461 | Full Studio run; the desk sheet fixed for phone screens; profile skill levels on their own line; checklist Part M, guide session 6, this closeout. |

Automated tests: 257 pass. stylua clean; selene has only the old Apartment warning.

## Your requirements, checked

| Requirement | Result | How |
|---|---|---|
| Levels 1 to 10 from existing XP, no resets, the approved thresholds | ✅ Lune and Studio | Saved XP gives the right level on join; the ten thresholds are tested; nothing in the save is rewritten. |
| Recognition only: no change to pay, XP rewards or job availability | ✅ Lune (source checks) | The level, course, certificate and guidance code is checked to never touch cash, XP, skill XP, stars, reputation or which calls ring. |
| Extensible past 10 | ✅ Lune | Adding thresholds to `SkillLevels.EXTENSIONS` raises the cap with no other change. |
| Each skill independent; no permanent choice | ✅ Lune and Studio | Levels, courses and certificates are per skill; several can be held. |
| Courses free; next 3 qualifying jobs at 85%+; no quizzes | ✅ Lune and Studio | Fee 0; a Cleaning job and an 80% Gardening job didn't count; three 95% Gardening jobs did. |
| A course never prevents unrelated jobs | ✅ Lune and Studio | Other skills' calls ring and pay as usual during a course. |
| Course progress persists between sessions | ✅ Lune (saved course carries over); ⏳ published game (M-C1) | Studio has no saving. |
| Certification: level 5, the course, 90% average, at least 5 rated, up to the last 20; permanent, no fee, no expiry | ✅ Lune and Studio | 89.8% refused, exactly 90% accepted; 4 rated jobs refused; issued once and never removed. |
| No certified-only assignments in Maplewood | ✅ | None added. `Qualifications.meets` is ready for Westbridge content. |
| Guidance reflects actual experience and interests | ✅ Lune and Studio | Interests are the skills with the most finished jobs. After two Gardening jobs and a Dog Walking job: "leans to Landscaping and Animal Care". |
| Guidance never restricts; multiple professions; nothing lost on a change of career | ✅ Lune | It only reads the save; the last suggestion is always an untried skill; a test switches direction and the old certificate stays. |
| Maplewood center now; Westbridge Enterprise Center planned only | ✅ | `Config/CareerCenters`: Maplewood open with two desks; Westbridge "Planned" with its six services and no desks, nothing built in the world, not named to players. |

## Changes from the plan (for your review)

- **A course needs the skill at level 3, not player level 10** (9.2). A player can train before
  the Skills app opens; the desk shows how far they have to go.
- **The Later card doesn't name Westbridge.** It says advanced training, specialized
  certifications, business registration and commercial work are planned, and that everything
  earned carries over.
- **Customer Service isn't counted as an interest** unless it's the only skill worked, because
  every job gives it.
- **The certificate wall shows the players in this server** (six frames, newest first, "+N more"
  on a frame when a player holds several). It isn't a global wall.
- **Two fixes from the 9.5 run:** the desk sheet now sizes itself to the area inside the phone's
  top bar (it ran 2 px past the top and bottom on an iPhone 17 Pro); the profile puts each skill's
  level on its own line (it split "Level" from the number).

## Still open (kept in the master checklist and the testing guide)

- **M-C, the published game:** levels, courses and certificates kept after rejoining; a course and
  certificate earned through real play; readability on your phone; the wall on a second player's
  own screen (M-C4).
- Earlier milestones' published-game, persistence and physical-device checks (Parts K and L-C) are
  unchanged and still open.

## Known limitations

- The thresholds, the 85% and 90% bars and the 3-job course length are provisional until the
  Milestone 10 economy and progression review.
- The queued level-up card can show stale numbers, and some interior walls look dark from certain
  camera angles. Both were there before Milestone 9.
