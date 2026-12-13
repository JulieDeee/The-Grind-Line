# Milestone 8 closeout: social and community (2026-12-13)

Plan: [MILESTONE_8_PLAN.md](MILESTONE_8_PLAN.md). Checklist: Part L of
[MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md). Your sessions: guide session 5 in
[PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md).

**State:** development complete and approved 2026-12-13, with the deviations below accepted. Studio testing with one and two players
is done and passed. Published-game and phone checks are open (below), as for Milestones 7, 7A
and 7B.

## What was built

| Phase | Commit | Place version | What |
|---|---|---|---|
| 8.1 Social foundation | 72494f6 | 443 | Contacts → People tab, public profiles (no cash or Bank; earnings only if the player opts in), invitations to community events with "Who can invite me", cooldowns and blocking |
| 8.2 Community activities | 6edf5e1 | 446 | Evening Social at the park gazebo (every hour at :45, achievement only), running together (who's running, "Finished with …"), three Community achievements, Invite players here |
| 8.3 Leaderboards | eec8ee5 | 449 | Level in the player list; lifetime Professional XP for Roblox's Friends and Global tabs; the experience-wide weekly Community Board (lobby wall and Community app), reset Monday 00:00 UTC |
| 8.4 Testing and closeout | d48de1e, d011c18 | 450 | Checklist Part L and guide session 5; leaderboard writes made upward-only; two-player Studio test |

Automated tests: 247 pass. stylua clean; selene has only the old Apartment warning.

## Your eight verification points

| Point | Result | How |
|---|---|---|
| Each player gets the correct weekly job count | ✅ Studio, two players | Player1 3 (then 4 after another real job), Player2 5. A real finished job adds 1; a quit job adds nothing (one-player test). |
| Both players see the same Community Board | ✅ Studio, two players | Both phones and the lobby wall: Player2 5, Player1 3, each phone highlighting only its own row; Player2's phone picked up Player1's 4. Across servers: needs the published game (L-C6). |
| Invitations respect privacy settings and cooldowns | ✅ Studio, two players | No one and Friends only refused; a decline shows only "Not this time"; a second invitation within 5 minutes refused; refused while ringing or on a job. Blocking and real friends: published game (L-C1, L-C2). |
| No access to another player's financial information | ✅ Studio, two players, and Lune | Every field of the other player's profile checked: no cash, Bank or balance; earnings only after that player opts in. The board and app never show money. |
| Running together awards participation and achievements | ✅ Studio, two players | Both finished and were rewarded; "Finished with Player1"; both got Running Mates when the run closed, and Community Regular after a Social. |
| A Social can't be counted twice in one event | ✅ Studio, two players, and code | Each player counted once; stepping out mid-event and back, and again after finishing, added nothing. The server guards it twice: once in memory for that event and once in the save with the event's key (also across servers). |
| The weekly rollover never carries last week's count | ✅ Lune | A save holding 900 jobs from last week shows 0 this week, and the next job makes it 1. Last week's stored value falls below this week's read range, and a late write of it can't replace this week's. Live reset: L-C7. |
| Failed or delayed writes recover without losing or duplicating jobs | ✅ Lune and code; fixed in 8.4 | Scores are totals copied from the save, so a retry can't add a job twice. A failed write is retried a minute later, even after the player has left; if the server closes first, the next join writes again. **Fixed:** a late retry could have overwritten a newer, higher count from another server. Writes now only ever raise a value (UpdateAsync). |

## Changes from the plan (accepted or for your review)

Accepted earlier: PeopleApp as its own script, the remote names, the community counts kept in
each event's record, the top-100 limit, the 5-minute refresh, the board's size and place, and
last week's top 3.

New in 8.3 and 8.4, for your review:
- **One weekly store** (`WeeklyJobs`, with the week carried in the value) instead of one store per
  week, so nothing piles up, the reset needs no deletion, and one RTBF template covers it.
- **The board shows only the top 10 for jobs.** The plan also listed this week's Running Club and
  Evening Social regulars; left off to match your spec.
- **"They're busy right now"** was what a sender saw when the other player was on a job or a
  call. Changed on your decision (2026-12-13): a busy player now reads "Not this time", like every
  other refusal, so the sender learns nothing about what the player is doing.
- **Studio-only dev actions** `BoardJobs` (adds to the weekly count only, nothing paid) and
  `BoardRefresh`.

## Still open (kept in the master checklist and the testing guide)

**Milestone 8, published game (you, guide session 5):** blocking (L-C1), Friends only with real
friends (L-C2), Invite friends to play (L-C3), settings and counts after rejoining (L-C4), the
Friends and Global tabs after your Creator Hub steps (L-C5), the board across two servers with
offline players (L-C6), and the Monday reset (L-C7).

**Earlier milestones, unchanged:**
- Milestones 3 to 7: Parts B, C and D of the master checklist and guide sessions 1 to 4 (two
  players in the published game, leaving and rejoining, the phone, real pacing).
- Milestone 7A: the delivery-route checks in guide session 1 (1.12 to 1.16).
- Milestone 7B: the physical-device checks (section 5, rows 5.8 to 5.12; guide session 3, part R).
  Report rotation-lock problems before any change to the default rotation preference.
- Persistence: everything that needs saves (Studio here has no API access).

**Your Creator Hub steps:** in MILESTONE_8_PLAN.md, "Your Creator Hub steps (Phase 8.3)".

## Known limitations

- Ranks beyond the top 100 show "Outside the top 100" (accepted).
- The board refreshes every 5 minutes; your own count is always current.
- In Studio the board can only show the players in that server ("Studio preview").
- Blocking can't be tested between Studio test players.

Milestone 9 has not been started. Its proposal is in [MILESTONE_9_PLAN.md](MILESTONE_9_PLAN.md).
