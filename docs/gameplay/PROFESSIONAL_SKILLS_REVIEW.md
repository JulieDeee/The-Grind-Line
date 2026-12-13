# Professional skill experience: technical review (2026-12-09)

Approved and built on 2026-12-09 (see "As built" at the end). It lays the foundation for careers and business ownership (see the
long-term section of [MAPLEWOOD_ROADMAP.md](../world/MAPLEWOOD_ROADMAP.md)): every finished job
earns experience in one or more professional skills, separate from player XP. Nothing here
changes job pay, player XP or levels.

## What exists today

| Piece | Where | What it gives us |
|---|---|---|
| Job definitions | `src/shared/Config/Jobs.luau` | One table per job (`pay`, `xp`, steps). The group dog walk has a `pack` list with pay and XP for 2, 3 and 4 dogs, read by `DogWalks.terms`. A new field on a job is all a job needs. |
| Save data | `src/server/Data/Template.luau` | ProfileStore profile. New fields are filled in for old saves by `Reconcile`. Reshaping data goes through `Migrations.luau` with a `DataVersion` bump (version 1 today, no steps yet). |
| Paying a job | `JobService.complete` | The only place a job pays. It reads the job id and pack size from the server's own job record, never from the client, and ends with `finish()`, which removes the job, so it can't pay twice. Nothing in it waits (no yields), so it can't be run twice at once. |
| Quitting, cancelling, leaving | `JobService.abandon`, `cancel`, `dropFor` | All go through `finish(player, false)` and never reach `complete`. |
| Per-job counts | `Stats.ByJob` (job id → jobs finished) and `Contacts[customer].byJob` | Added in Milestone 3 Stage A. Jobs finished before that only count in `Stats.JobsCompleted`. |
| Skills app | `src/shared/Config/Apps.luau` | Listed, unlocks at level 10, has no screen yet. |

The existing design already meets most of the safety requirements: awards can only happen
inside `complete`, which runs once per job on the server.

## Proposed design

### 1. Skills config: `src/shared/Config/Skills.luau` (new)

The list of skills, in display order. Adding a skill is one line.

```lua
Skills.LIST = {
	{ id = "Landscaping", name = "Landscaping" },
	{ id = "PropertyMaintenance", name = "Property Maintenance" },
	{ id = "Cleaning", name = "Cleaning" },
	{ id = "AutomotiveCare", name = "Automotive Care" },
	{ id = "AnimalCare", name = "Animal Care" },
	{ id = "Logistics", name = "Logistics" },
	{ id = "CustomerService", name = "Customer Service" },
}
```

It also holds `Skills.awardFor(job, dogs)`, the one function that says what a finished job earns.
It has no Roblox code, so Lune can test it, like `Levels` and `DogWalks`.

Skill levels are left out for now. When the Skills app needs them, a curve like
`Levels.XP_TO_NEXT` turns saved experience into a level. Saving only the total experience means
the curve can change later without touching any save.

### 2. Awards on each job: `Jobs.luau`

A new optional field on each job, and on each group walk size:

```lua
GroundsMowing = {
	...
	skills = { Landscaping = 95, CustomerService = 10 },
},
GroupDogWalk = {
	...
	pack = {
		{ level = 4, dogs = 2, pay = 125, xp = 55, estimatedSeconds = 130, skills = { AnimalCare = 55, CustomerService = 5 } },
		{ level = 5, dogs = 3, ..., skills = { AnimalCare = 65, CustomerService = 5 } },
		{ level = 6, dogs = 4, ..., skills = { AnimalCare = 75, CustomerService = 5 } },
	},
},
```

The award sits with the job's pay and XP, so a new job brings its skills with it. A group walk
reads the size that actually went (the same lookup as `DogWalks.terms`), falling back to the
job's own `skills`.

**Suggested first values** (for your review): the job's main skill gets the same number as its
player XP, and jobs where you deal with the customer add a little Customer Service.

| Job | Player XP | Skill experience |
|---|---|---|
| Garden Cleanup | 25 | Landscaping 25, Customer Service 5 |
| Lawn Mowing | 35 | Landscaping 35, Customer Service 5 |
| Car Wash | 45 | Automotive Care 45, Customer Service 5 |
| Dog Walking | 45 | Animal Care 45, Customer Service 5 |
| Group Dog Walk (2 / 3 / 4 dogs) | 55 / 65 / 75 | Animal Care 55 / 65 / 75, Customer Service 5 |
| Window Cleaning | 55 | Cleaning 30, Property Maintenance 25, Customer Service 5 |
| Grocery Delivery | 20 | Logistics 20, Customer Service 10 |
| Leaf Blowing | 65 | Landscaping 65, Customer Service 5 |
| House Cleaning | 75 | Cleaning 75, Customer Service 5 |
| Fence Painting | 85 | Property Maintenance 85, Customer Service 5 |
| Pressure Washing | 100 | Property Maintenance 70, Cleaning 30, Customer Service 5 |
| Grounds Gardening | 75 | Landscaping 75, Customer Service 10 |
| Grounds Mowing | 95 | Landscaping 95, Customer Service 10 |

Flat amounts for now. Customer Service could later scale with quality (a perfect job earns more),
but that's a balance decision for the career plan.

### 3. Save data: `Template.luau`

One new top-level field:

```lua
SkillXP = {} :: { [string]: number }, -- skill id -> total experience
```

- It is keyed by skill id, so a new skill needs no data change: its entry appears the first time
  it is earned. An entry for a skill that is later renamed or removed stays in the save
  untouched (and a migration can move it).
- Old saves get the empty table from `Reconcile`, so they keep loading.
- It sits beside `TotalXP`, not inside `Stats`, because it is progress, not a record. When
  certifications and careers come, they get their own fields (for example `Certifications`);
  nothing in this design needs to change for them.

### 4. Awarding: a small `SkillService` and one change in `JobService.complete`

```lua
-- in JobService.complete, in the same update that counts the job in Stats.ByJob
local skills = Skills.awardFor(def, if job.pack then #job.pack else nil)
PlayerDataService.update(player, function(d)
	...
	stats.ByJob[job.jobId] = (stats.ByJob[job.jobId] or 0) + 1
	for id, amount in skills do
		d.SkillXP[id] = (d.SkillXP[id] or 0) + amount
	end
end)
```

- **Server-side and validated:** the amounts come from the server's config, picked by the job id
  and pack size in the server's job record. The client sends nothing. `Skills.awardFor` only
  returns known skill ids and whole positive amounts. A Lune test checks the whole Jobs table
  against the skills list, so a typo fails the tests instead of saving a bad key.
- **Once per assignment:** it lives in `complete`, which pays once and removes the job. Writing
  the skill experience in the same update as `Stats.ByJob` means the two can never drift apart
  (they are saved together, all or nothing).
- **Nothing for quitting or cancelling:** those never reach `complete`.
- **Group dog walking:** the pack size that went decides the award, like the pay.

`SkillService` (about 40 lines) holds `get(player)` for the future Skills app and sends the
player their skill totals: either player attributes (`Skill_Landscaping`, small and automatic) or a
`GetSkills` request when the app opens. The reward card can carry the skill gains in its
`JobReward` message now, and show them once the Skills app is designed.

The Studio dev panel's "Reset my data" should also clear `SkillXP`.

## One-time backfill for existing players

**Can `Stats.ByJob` support it?** Yes, with three limits:

1. **Jobs before Milestone 3 Stage A** count only in `Stats.JobsCompleted`, not by job.
   `JobsCompleted` minus the sum of `ByJob` gives how many. At that time there were only three
   jobs (garden cleanup, mowing, car wash), so the split is unknown. The safe choice is to skip
   them. If you'd rather reward them, Landscaping 25 each (the lowest of the three) never
   over-awards anyone.
2. **Group walks** don't record how many dogs went. The backfill uses the 2-dog award, so it never
   gives more than was earned.
3. **Quality** isn't recorded, which doesn't matter with flat awards.

**How it avoids double awards:** the backfill is a migration step (`STEPS[1]`, data version 1 to
2), not something that runs on every join:

- A migration runs once per save. The version number goes up in the same saved document as the
  skill experience, so the two are saved together or not at all. If a server crashes before
  saving, the next join starts again from the untouched version 1 data.
- New players start at version 2 (the Template uses the current version), so they are never
  backfilled. From then on, skill experience only comes from `complete`.
- The step builds `SkillXP` itself, because migrations run before `Reconcile`.
- Rule for later: never re-run a backfill from `ByJob` after skill experience is being awarded
  live, because those jobs are already counted. A rebalance of the awards would need its own
  migration that adjusts the difference.

Rollout note: after a data version bump, a server still running the old code refuses saves made by
a new server ("this server is out of date", the existing protection), so old servers should be
shut down when this is published.

If the game has no real players yet (Studio test saves reset after every test), the backfill
still costs little (about 20 lines and two tests) and keeps the promise for any saves that exist.

## Implementation size

Small, about half a day including a Studio test:

| Change | Size |
|---|---|
| `Config/Skills.luau` (list and `awardFor`) | new, about 50 lines |
| `Config/Jobs.luau`: `skills` on 13 jobs and 3 walk sizes | about 20 lines |
| `Data/Template.luau`: `SkillXP` | 2 lines |
| `Data/Migrations.luau`: the backfill step, version 2 | about 25 lines |
| `SkillService.luau` (get, send to the client) | new, about 40 lines |
| `JobService.complete`: award in the existing update | about 6 lines |
| `DevService` reset clears `SkillXP` | 1 line |
| Lune tests: config check, `awardFor` by pack size, backfill (including old jobs and group walks), the step runs only once, new players start at version 2 | about 80 lines |

No change to pay, player XP, levels, stars, calls, or any screen.

## Not in this step

Certifications, choosing a career, owning a business, employees, contracts, skill levels on
screen, and Community Center services. The design leaves room for each: they read `SkillXP` and
add their own save fields.

## As built (2026-12-09)

Built as proposed, with the suggested values and the backfill skipping jobs from before
`Stats.ByJob` existed. Differences from the proposal:

- **No separate `SkillService`.** `PlayerDataService` already republishes attributes after every
  change, so it now also sets one attribute per skill (`SkillXP_Landscaping`, and so on) for the
  Skills app to read. The award itself is in `JobService.complete`.
- **`Skills.add`** adds an award to the saved totals, and **`Skills.isValidAward`** checks one
  (used by the tests).
- **The backfill amounts are copied into `Migrations.SKILL_BACKFILL`**, not read from
  `Config/Jobs`. A shipped migration step must never change, so a later rebalance of the job awards
  can't change what the backfill gave.
- **The reward message** (`JobReward`) carries the skill gains as `skills`, for the reward card to
  show later. The card itself is unchanged.

Files: `src/shared/Config/Skills.luau` (new), `Config/Jobs.luau` (`skills` on every job and walk
size), `src/server/Data/Template.luau` (`SkillXP`), `Data/Migrations.luau` (version 2 and the
backfill), `JobService.complete`, `PlayerDataService` (attributes), `DevService` (reset clears
`SkillXP`), and 9 new Lune tests (59 pass).

Tested in Studio: a finished lawn mowing job gave Landscaping 35 and Customer Service 5, with the
same pay ($75 + $15 tip) and XP (35) as before. A quit car wash and a cancelled house cleaning gave
nothing. A 4-dog group walk at level 6 gave Animal Care 75 and Customer Service 5 ($175, 75 XP as
before). The backfill is covered by the Lune tests (Studio test saves start fresh at version 2):
it credits by job, counts group walks at the 2-dog award, ignores unknown jobs, leaves XP and job
counts alone, and doesn't credit again on the next load.

## Quality multipliers: review (2026-12-09, waiting for approval)

Proposal: finished-job quality multiplies the skill experience. Player XP, pay, tips and stars
don't change.

| Quality (the reward card's whole percent) | Skill experience |
|---|---|
| 85–89% | 1.00× |
| 90–94% | 1.10× |
| 95–99% | 1.25× |
| 100% | 1.50× |

### How quality is decided today (all on the server)

- **Jobs with spots** (mowing, weeds, leaves, mud, paint, windows...): the share of spots the
  player cleared, averaged over the measured steps. The job can be finished from 85%, so every
  value from 85% to 100% happens.
- **Dog walks and group walks:** 100% with both optional stops, 95% with one, 85% with none.
- **Grocery deliveries:** 100% within the target time, 95% within 1.5× of it, 85% slower.

Walks and deliveries only ever give 85, 95 or 100, so the 90–94% tier never applies to them.

### Skill experience per minute

A job's total time = about 45 seconds between jobs (the next call, answering, getting there) +
the work. For spot jobs, the work time at 85% is somewhere between 85% of the full time
(clearing evenly) and 75% (the last spots are the slowest to find); both are shown.

| Job | Award at 1.00× | 85% | 90% | 95% | 100% | 100% vs 85% |
|---|---|---|---|---|---|---|
| Garden Cleanup | 30 | 15–16 | 16–17 | 17–18 | 20 | 1.25–1.35× |
| Lawn Mowing | 40 | 20–21 | 21–22 | 23–24 | 27 | 1.25–1.35× |
| Car Wash | 50 | 20–22 | 22–23 | 24–25 | 27 | 1.25–1.35× |
| Window Cleaning | 60 | 28–30 | 29–31 | 32–33 | 37 | 1.25–1.35× |
| Leaf Blowing | 70 | 35–37 | 37–39 | 40–42 | 47 | 1.25–1.35× |
| House Cleaning | 80 | 50–53 | 53–56 | 59–61 | 69 | 1.3–1.35× |
| Fence Painting | 90 | 56–60 | 60–63 | 66–68 | 77 | 1.3–1.35× |
| Pressure Washing | 105 | 58–62 | 62–65 | 68–70 | 79 | 1.25–1.35× |
| Grounds Gardening | 85 | 26–28 | 27–29 | 29–31 | 34 | 1.2–1.3× |
| Grounds Mowing | 105 | 28–31 | 30–32 | 32–34 | 37 | 1.2–1.3× |
| Dog Walking (the stops make the walk 1.3× longer) | 50 | 22 | – | 25 | 28 | 1.3× |
| Group Dog Walk, 2 dogs | 60 | 23 | – | 26 | 29 | 1.25× |
| Grocery Delivery | 30 | 13 (slow) | – | 21 | 26 | about 2× |

(Skill experience per minute, all skills of the job together.)

**What this means:**
- **Perfect players move up 25–35% faster in time, not 50%.** Finishing every spot takes longer,
  which eats about a third of the bonus. A player who always stops at 85% still progresses at a
  good rate, but someone aiming for 100% reaches a skill goal in about three-quarters of the time.
  That matches the request (better work, faster growth) without making 85% feel pointless.
- **90% barely changes anything** (+5–8% per minute) and **95% gives +15%**. A smooth ladder; the
  big step is at 100%, the same place the 20% tip is.
- **The long Grounds jobs gain less** (1.2–1.3×), because their last spots are a smaller part of a
  long job. Fine as it is.
- **Walks and deliveries are easy to do perfectly** (take the two optional stops; walk straight to
  the door), so most players will get 1.50× on them, and their quality averages will sit near
  100%. That's fair (the stops cost 30% more walking, and being slow on a delivery is the only way
  to miss), but quality averages should only ever be compared within one skill.
- The multipliers stack with nothing else and can't be farmed: quality comes from the server's
  own count of cleared spots, stops and times, and the job's minimum time still applies.

**Recommendation: use the proposed multipliers as they are.** They are in the config, so a
balance pass can change them later without touching saves (the multiplier is applied when the
job finishes; totals stay as earned).

### Details

- **Tier boundaries** use the same small rounding allowance as the tips, so the multiplier always
  matches the percent on the reward card (99.6% shows 99% and gets 1.25×, the same as it gets the
  10% tip, not the 20%).
- **Rounding:** each skill's amount is rounded to a whole number (Customer Service 5 becomes 6 at
  1.10× and at 1.25×, 8 at 1.50×). Saved totals stay whole.
- **Below 85%** (only possible through the Studio dev panel): 1.00×.
- **Config:** `Skills.QUALITY_BONUS`, the same shape as the tip tiers:
  `{ { at = 1, multiplier = 1.5 }, { at = 0.95, multiplier = 1.25 }, { at = 0.90, multiplier = 1.10 } }`,
  1.00× below the last. Tests check the order and that no multiplier is under 1.
- **The backfill** stays at 1.00× (quality was never recorded, and 1.00× never over-awards).

### Quality records per skill

A job counts toward each skill it awards (a window cleaning counts for Cleaning, Property
Maintenance and Customer Service). Customer Service is in every job, so its record is the
player's overall work record, which suits referrals and luxury clients later.

New save field, beside `SkillXP` (which stays the total skill experience, so there is one source
of truth for it):

```lua
SkillStats = {} :: { [string]: {
	jobs: number,         -- finished assignments that awarded this skill (backfilled)
	rated: number,        -- of those, finished since quality was recorded
	qualityTotal: number, -- sum of their whole percents (lifetime average = qualityTotal / rated)
	perfect: number,      -- finished at 100%
	recent: { number },   -- the last 20 whole percents, oldest first (the rolling average)
} },
```

- **Small and fixed in size:** whole percents only, at most 20 recent ones per skill (about 170
  numbers for all seven).
- **The rolling 20 is what lets players improve:** after 20 good jobs, the old ones are gone from
  it. Future requirements should read the rolling average (plus a minimum number of jobs), never
  the lifetime average alone, so no one is held back for good by how they started.
- **Server-side, once:** recorded in `JobService.complete`, in the same save update as the skill
  experience and the job count, from the same quality that sets the tip. Quitting and cancelling
  never get there.
- **Old saves:** `Reconcile` adds the empty table. A one-time step (data version 2 → 3) fills
  `jobs` from `Stats.ByJob`, like the skill experience backfill. Quality was never recorded per
  job, so `rated`, `qualityTotal`, `perfect` and `recent` start at zero for everyone; the Skills
  app shows "not rated yet" until the first job. (`Stats.PerfectJobs` exists, but not by job, so
  it can't be split between skills.)

### Size

Small, about half a day with a Studio test:

| Change | Size |
|---|---|
| `Config/Skills`: `QUALITY_BONUS`, `multiplierFor`, awards with quality, `record` (updates a skill's record) | about 60 lines |
| `Template`: `SkillStats` | 3 lines |
| `Migrations`: step 2 (job counts), version 3 | about 20 lines |
| `JobService.complete`: pass the quality; record the stats in the same update | about 8 lines |
| `DevService` reset clears `SkillStats` | 1 line |
| The reward message carries the multiplier (the card itself unchanged for now) | 1 line |
| Lune tests: every tier and boundary, rounding, the rolling 20, averages, the backfill step, saves already at version 3 | about 100 lines |

No change to pay, tips, player XP, levels or stars.

## The Skills app (2026-12-12, Milestone 7.5)

The Skills app opens at level 10 with Maplewood Professional. It is read-only: skill XP, the
job-to-skill mappings, the quality multipliers, pay, regular XP and reputation are unchanged. The
only config change is an icon and a one-line description for each skill in `Config/Skills`.

- **Overview:**
  - the recognition card;
  - total professional experience (the seven skills' XP added up);
  - the three strongest skills;
  - the work history. All of it comes from saved figures (`Util/WorkHistory`), and anything
    missing shows as unavailable.
- **My Skills:** all seven skills, including any with 0 XP.
  - Each card shows the icon, name, XP and a bar. The bars compare skills with each other, are not
    levels, and the app says so.
  - Tapping a skill opens its description, its job types, jobs finished, average quality and
    perfect jobs (from `SkillStats`).
- **Career:** information only. Skill levels, professional training, certifications and career
  opportunities are shown as "Coming later", with no thresholds.

Average quality in the work history uses Customer Service's record. Every job gives Customer
Service XP, so it covers every rated job. Quality has been recorded since 2026-12-10; when a player
has older, unrated jobs, the app says how many jobs the average covers.

The server sends the figures (`GetSkills`) and pushes updates after every job (`SkillsUpdate`).
