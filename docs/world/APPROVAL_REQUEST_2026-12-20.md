# Approval request, 2026-12-20: the Level 11–12 job inventory

*Executive Development, for Julie. One list, with a recommendation for each. Nothing here changes
until she answers. The inventory itself is
[LEVEL_11_12_JOB_INVENTORY.md](../gameplay/LEVEL_11_12_JOB_INVENTORY.md) (Gameplay, a93a694).*

## Her five answers

1. **Level 11 can support 162 unique jobs** (168 with the Enterprise Center). Of these:
   - 8 are playable;
   - 101 can be built now with existing mechanics;
   - 13 wait on a Studio check;
   - 40 wait on the vehicle safety rule.

   If every check fails and the rule never releases anything, it's 109. The 103, the 27 Wave A jobs
   and the 24 vehicle-safety jobs are all inside the 162, counted once.
2. **Level 12 has 9 unique jobs, all built.** It reaches 13 with recommendation 6 below. Level 12 is thin.
3. **17 are playable now** (version 97): 8 at Level 11 and 9 at Level 12. Checkpoint 1's 8 are built
   and next in line.
4. **101 can be built now with existing mechanics:**
   - Wave A's 27, including checkpoint 1's 8;
   - 3 window jobs at today's customers;
   - 51 for the customers she approved on 2026-12-19 (Ms. Tran, the five Motor Row managers,
     Mrs. Ingram);
   - 20 at the four Level 12 businesses (decision 1).
5. **What needs development or approval:**
   - every unbuilt job's pay and XP, which come in short lists, one per checkpoint;
   - the decisions below;
   - 13 Studio checks;
   - the vehicle safety rule, for 40 jobs.

## Decisions

| # | Decision | Recommendation | Why |
|---|---|---|---|
| 1 | **A1:** bring Level 12's four customers (Ms. Moretti, Mrs. Chen, Ms. Vasquez, Ms. Parker) in at Level 11 for their businesses' maintenance work. Their delivery jobs stay at Level 12 | **Yes** | 20 more Level 11 jobs from people the player already knows; no new customers. Their introductions move to Level 11 and need rewording, which Gameplay drafts for her |
| 2 | **A4:** the Enterprise Center's grounds (6 jobs) at Level 11 | **Not now** | Level 11 is already well above her 60–85 estimate. The grounds come in when the building opens |
| 3 | **Sawyer's contractor counter:** shorten its south end by 5 studs, so the store opens straight into the warehouse | **Shorten it** | Pictures: captures/sawyer/doorway-today.jpg and doorway-proposal.jpg. The guide's walk drops from 183 studs to 66, and Mr. Sawyer's sweep stays one job of about 90 seconds. Nothing else in the building changes. **The alternative gives no job:** split in two, each half is about 45 seconds, under the 70-second rule, so both would be held back |
| 4 | **The long-pause rule:** if a vehicle keeps a job paused for 2 minutes, the worker may hand it back with no star lost. Is the work done so far paid? | **Yes, and paid for the share done** | A pause is never the worker's fault. Paying only for the share done gives nothing extra to farm |
| 5 | **Five Motor Row apron and drive washes:** hold them under the vehicle rule (T&L), or offer them now | **Hold them** (T&L's recommendation) | Cars will use those drives. The rule's pause isn't built yet, and safety comes first. It's 5 of 162 |
| 6 | **Level 12's ideas:** the produce, parcel and linen rounds and the event tear-down | **Yes to these 4; the other 3 later** | The rounds reuse the existing multi-stop delivery mechanic, and the tear-down reuses event setup. Level 12 goes from 9 to 13. Car-trunk orders wait for a car players can buy; serving and small collections aren't designed |
| 7 | **A wording bug in Mrs. Bennett's approved introduction:** it reads "Mr. Collins speaks highly of your a document run" | **Fix it** | The job's work words become "document runs", so it reads "speaks highly of your document runs". Only the wording changes |
| 8 | **Two new window jobs:** Town Hall's 3 reachable panes, and the Spa's 13 panes (Mr. Delgado) | **Yes, both** | Existing customers and the existing mechanic. Gameplay sizes them against the 5-minute limit |
| 9 | **The icon packs' save field:** the pack in use, the packs owned, and the Robux receipts | **Yes** | Gameplay checked it's safe for existing saves (it's added to old saves without a version change). Robux packs go through the one receipt handler the wallpapers use |

## Decided by Julie (2026-12-20)

All nine decisions are answered in her directive,
[DIRECTIVE_2026-12-20_LEVEL_11_12_EXPANSION.md](DIRECTIVE_2026-12-20_LEVEL_11_12_EXPANSION.md):
- **Approved:** 1, 3 (plus more light inside Sawyer's), 5, 6 (with a bigger Level 12 expansion), 7, 8 and 9.
- **Approved with safeguards:** 4. The worker is paid in proportion to verified work only: nothing
  for waiting, no tip or completion star, and no double payment. Partial XP is reviewed separately.
- **Deferred:** 2.

## Part 2: the pay and XP framework (Gameplay, main 6357cdd)

The framework is [PAY_XP_FRAMEWORK.md](../gameplay/PAY_XP_FRAMEWORK.md). Its tool reran clean for Executive Development (`lune run tools/pay-xp/framework`).

**Why it's needed.** Today a Level 11 player earns more XP a minute by repeating Maplewood's best jobs than by doing Westbridge work, which her directive rules out:

| | XP a minute, all in |
|---|---|
| Maplewood: home cleaning | 61 |
| Maplewood: pressure washing | 58.5 |
| Maplewood: fence painting | 58 |
| Westbridge today | 42–45 |

"All in" counts waiting for the call, answering it, travel and the reward card.

| # | Decision | Recommendation | What it means |
|---|---|---|---|
| 1 | **The framework** | **Approve** | **Pay stays $125 a measured minute**, so the 17 playable jobs keep their pay. **XP becomes 70 a minute of the job**, counting 25 s for the call and reward card, plus 10% for each harder factor (several steps or stops, extra gear such as a bike's cargo, a qualification), at most +30%. Every Westbridge job must beat Maplewood's best by at least 10%, and the tool refuses any that doesn't. The lowest today is 14% ahead. **The 17 playable jobs get more XP** (for example, the Travel Center wash goes from 150 to 240). Maplewood never changes. Equipment makes work faster but never changes a job's pay or XP. Once approved, every job priced this way goes in without asking her. Only exceptions come to her |
| 2 | **Level 11 → 12 length** | **Raise it to 4,500 XP** | With more XP a job, the 3,000 in her new table takes about 46 minutes of play instead of about 69. 4,500 keeps Level 11 about as long as before, while it fills with new work. Keeping 3,000 makes Level 11 quicker |
| 3 | **Partial XP after a two-minute vehicle block** (decision 4's separate review) | **Approve, with the four conditions** | XP in proportion to the verified work, only if the server saw the area blocked for the full two minutes, the vehicle wasn't the player's own or a party member's, at least a quarter of the work was done, and only once per customer an hour. Until she decides, a returned job gives no XP |
| 4 | **The five Robux icon pack products** (UI/UX & Phone) | **Create them** | Neon Nights, Cosmic Dreams and Midnight Carbon at 10 Robux, Rose Gold Society at 15 and Royal Prestige at 20, each named "… icon pack", with "Phone app icons for The Grind Line." and its own approved icon as the picture. They're made in The Grind Line's experience like the wallpapers. Buying still waits for her purchase-test decision (approval request E) |

**Decided by Julie (2026-12-20),** verbatim in [APPROVALS_2026-12-20_PAY_XP_CHECKPOINT1.md](APPROVALS_2026-12-20_PAY_XP_CHECKPOINT1.md):
1. **The framework: approved,** with cash-economy monitoring added (earnings an hour, standard against upgraded gear, bike deliveries against maintenance, tips, and buying power).
2. **Level 11 → 12 stays at 3,000.** No threshold goes up without her approval.
3. **Partial XP: approved,** with her conditions. The once-per-customer-an-hour limit stays for now. Watch for legitimate repeated blocks, and review whether server-checked tracking can replace the hourly limit.
4. **The five Robux products: approved.** Purchases stay disabled until purchase testing is done and approved. Ten more packs are in production, priced separately.
5. **Checkpoint 1: all eight approved** at the figures below. Complete QA, check every job can be reached by a call and passes vehicle safety, then save the build for her to publish.

**Checkpoint 1's 8 jobs under the framework** (from the measured times; they stay unoffered until she approves):

| Job | Time | Pay · XP |
|---|---|---|
| Mr. Ortiz, racked aisles sweep | 135 s | $280 · 185 |
| Mr. Ortiz, forecourt wash | 195 s | $405 · 255 |
| Mrs. Becker, pick aisles sweep | 90 s | $190 · 135 |
| Mrs. Becker, side strip leaves | 150 s | $315 · 205 |
| Mr. Sawyer, forecourt leaves | 240 s | $500 · 310 |
| Mr. Hayes, forecourt leaves | 75 s | $155 · 115 |
| Mrs. Bennett, lobby and hall sweep | 75 s | $155 · 115 |
| Mrs. Bennett, forecourt leaves | 75 s | $155 · 115 |

## What happens next

- Checkpoint 1's 8 jobs are timed in Studio and QA-tested. Their pay and XP come to her as one short
  list. Once she approves it, the build is saved for her to publish.
- Her answers here go to Gameplay, World, T&L and UI/UX & Phone the same day.
