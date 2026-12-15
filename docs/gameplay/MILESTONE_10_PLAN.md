# Milestone 10 plan: economy, progression and retention review (approved with revisions, 2026-12-13)

**State:** approved on 2026-12-13 with the revisions below, which **override** the
recommendations later in this document (sections 1–11 are the original proposal, kept for the
record). Phases 10.1–10.6 below are the approved scope.

**Closeout approved 2026-12-13** as development complete
([MILESTONE_10_CLOSEOUT.md](MILESTONE_10_CLOSEOUT.md)). Your decisions on the two proposals:
- **Welcome Back: deferred until after Westbridge development.** The Featured Skill and Weekly
  Goals already give optional reasons to return. Revisit it with real retention data. The
  proposal below is kept for then.
- **Preferred Work: approved as a simple build and built 2026-12-13.** It's a card in the Grind
  Line app (not the Career tab), with about **50%** of eligible calls (not 40%). A course comes
  first, and it uses course focus's code (`Calls.focusFor`, `Calls.focusOffers`).

## Approved revisions (2026-12-13)

**1. Economy and progression**
- **Option B is not adopted.** Level 10 keeps its 1,345 total XP. Your own playtesting found
  Maplewood's pace satisfying.
- **The 30–60 minute target is a guideline,** not a requirement. Enjoyable progression matters more
  than fast progression.
- **No changes** to job payouts, XP rewards, or the prices of equipment, the bicycle, cargo
  upgrades, clothing or furniture.
- **Every player's progress, purchases, qualifications and achievements stay as they are.**
- **Measure real gameplay first** (P1). Any later economic or progression adjustment comes from
  real data. P3's pay-per-minute changes are on hold until then.

**2. Career progression**
- **Course focus is approved:** about 50% of calls are relevant while a player is on a course.
  - These calls respect the existing rules: eligibility, customer availability, reservations and
    call safety.
  - Players still get calls outside their chosen profession.
- **Preferred Work is to be evaluated:** an optional setting to favor one profession, including
  after training. It can be changed or removed at any time. **An implementation estimate comes
  first,** before it's built.
- **No new Maplewood assignments** just to balance the thin skills. Westbridge brings more.

**3. Retention: opportunity, not obligation**
- **Featured Skill of the Day: approved.**
  - It rotates through all seven skills.
  - +25% skill XP (provisional) on finished assignments in that skill.
  - No extra cash; fully optional.
  - (This replaces P6's +50% and its extra call share.)
- **Welcome Back:**
  - no free cash for logging in;
  - propose a modest, temporary **regular XP** bonus earned by finishing assignments;
  - its eligibility, duration and amount come for approval before it's built;
  - it must not reward staying away on purpose.
- **Weekly Goals: approved.**
  - Optional goals, such as finishing assignments, joining community activities, finishing
    training or doing high-quality work.
  - Cosmetic rewards: clothing, accessories, furniture and profile emblems, reusing existing
    assets and screens.
  - They never interfere with career progression.
- **General rules:**
  - no mandatory daily activities;
  - no login streaks;
  - no penalties for missed days;
  - no loss of earned progress;
  - no rebirths;
  - no artificial waiting periods;
  - no daily login cash.

**4. Westbridge economic framework**
- Maplewood is foundational work and independent contracting. Westbridge brings commercial
  opportunities, professional development and business ownership.
- The framework must support:
  - higher-paying commercial assignments;
  - cars, pickup trucks and commercial vans;
  - private apartments, townhouses and residential properties;
  - advanced training and specialized certifications;
  - business registration and ownership, and business bank accounts;
  - commercial equipment;
  - employee recruitment and wages;
  - commercial contracts, competitive bidding and recurring service agreements;
  - business expansion and reinvestment.
- **Economic guidelines:**
  - prices come from realistic earning potential and hours of play at each stage;
  - money already earned in Maplewood keeps its value;
  - no cash caps, forced spending, money resets or artificial inflation;
  - employee wages are tied to active, revenue-generating assignments at first;
  - offline income and recurring operating expenses wait until business ownership is designed;
  - business accounting stays simple and enjoyable;
  - players can follow several professions and, later, own several businesses;
  - no Westbridge gameplay in Milestone 10.

**5. Long-term district progression**

| Levels | District | Focus |
|---|---|---|
| 1–10 | Maplewood | Residential assignments, foundational skills, equipment, bicycles, lifestyle |
| 11–20 | Westbridge | Commercial assignments, qualifications, vehicles, private property, businesses, employees, contracts |
| 21–30 | Brookhaven | Affluent customers, luxury properties, premium services, business expansion |
| 31–40 | Industrial district (concept) | Commercial fleets, industrial services, larger operations |
| 41–50 | Metropolitan district (concept) | Several companies, management, real estate portfolios |
| 51–60 | Financial district (concept) | Investments, acquisitions, large-scale entrepreneurship |

Levels 31–60 are concepts subject to future approval. At every stage players have meaningful ways
to earn, spend, save and reinvest.

**6. Robux monetization**
- **Cosmetic monetization is the initial direction,** but the architecture isn't locked to cosmetics.
- **Possible future products:**
  - premium clothing and accessories;
  - exclusive furniture collections;
  - vehicle skins and customization;
  - phone themes;
  - business branding packages;
  - premium architectural styles;
  - more outfit and customization slots;
  - premium profile customization.
- **Deferred for future review:** buying in-game cash, VIP memberships, convenience products, other
  opportunities.
- **Requirements:**
  - no paid random rewards;
  - no high-paying assignments locked behind Robux;
  - nobody needs Robux to progress;
  - no live Robux purchases in Milestone 10.
- Final decisions come closer to public launch, once Levels 1–30 are structurally complete.

**7. Analytics and measurement**
- Measure, where practical:
  - time to each level;
  - average assignment time;
  - earnings per hour;
  - job acceptance and decline rates;
  - the most and least popular assignments;
  - equipment and vehicle purchase timing;
  - spending patterns;
  - training enrollment and completion;
  - certification completion;
  - community participation;
  - session length;
  - retention;
  - where players commonly stop.
- Findings lead to recommendations, never automatic economy changes.

**8. Security and exploits**
- Document the speed-hack weakness.
- Address server-authoritative movement validation **before Westbridge development**. Legitimate
  bicycle travel, fitness speed gains and future motor vehicles must never be flagged.
- Keep the server-authoritative money and progression systems.
- Review duplicate rewards, repeated event claims, retention bonus abuse and other exploits.
- Keep players' financial information private.

**9. Scope and testing**
- **The XP curve adjustment is removed** from the scope.
- Reuse existing phone screens, achievements, notifications and assets. No new buildings, extensive
  content or major new Maplewood features.
- **All earlier open checks stay open:** published-game, persistence, multiplayer and physical-device.
- Update the roadmap, the checklist and the testing guide.
- Test, save, commit, push and document each phase.
- **Proceed without routine approvals.** Stop for a major gameplay, economic, monetization or
  architectural decision, or before any feature marked for further review.
- After the closeout, Milestone 11 waits for your approval. Milestone 11 is Maplewood readiness,
  performance, security and testing; then Westbridge.

## Approved phases

| Phase | What | State |
|---|---|---|
| **10.1 Analytics and the economy model** | `MetricsService` on Roblox's AnalyticsService: economy sources and sinks, a Level 1–10 funnel, job time, acceptance and declines, purchases, courses, certificates, events, sessions. `Util/EconomyModel` and its tests (the audit's tables from the real configs, the cherry-picking check). No gameplay change. | **Done 2026-12-13** (place version 465) |
| **10.2 Course focus, and two proposals** | About 50% of calls in the course's skill, inside every existing call rule. The Welcome Back proposal and the Preferred Work estimate are written for your approval and **not built**. | **Done 2026-12-13** (version 465); proposals below await you |
| **10.3 Featured Skill of the Day** | A daily rotation through the seven skills; +25% skill XP on finished assignments in it; no cash; shown on the Skills app. | **Done 2026-12-13** (version 466) |
| **10.4 Weekly Goals** | Three optional goals a week, cosmetic rewards from existing items and a profile emblem, shown in the Community app. | **Done 2026-12-13** (version 468) |
| **10.5 Frameworks** | Westbridge economic framework (`Config/Economy` and tested rules, no gameplay), the Robux framework, and the security review (the speed-hack weakness and the plan for movement validation before Westbridge). | **Done 2026-12-13** (no gameplay) |
| **10.6 Testing and closeout** | Lune, Studio (one and two players), checklist Part N, guide session 7, the closeout. | **Done 2026-12-13** (version 469, one player; two players passed at version 470, N-A9). [MILESTONE_10_CLOSEOUT.md](MILESTONE_10_CLOSEOUT.md) |

### Your requests during review (2026-12-13, place version 470)

- **The cha-ching is quieter:** volume 0.7 → 0.4.
- **Single deliveries can be ridden to the shop.** Hardware, Grocery and Threads deliveries work
  the same way.
  - You can ride your bike to the counter.
  - From the pickup to the door is still on foot. That's the timed part, so the tips and minimum
    times are unchanged.
  - In Studio, during a Hardware Delivery the bike rode to Hartwell (speed 26). After picking up
    the box, getting back on was refused with "Deliveries are on foot".
  - **Changed 2026-12-14 (your call: "if you upgrade to a bike you should be able to ride your bike
    to the deliveries"):** single deliveries are now ridden all the way. The bag rides in the
    basket if one is fitted (otherwise in hand) and is handed over on foot at the door, as a
    route's packages are. The minimum time is at the bike's limit (30 studs a second). Pay and the
    tip are unchanged, so riding earns more per hour. Checklist O18.

### 10.1 results: what is measured

`Server/MetricsService` logs to Roblox's AnalyticsService (Creator Hub → Analytics). It only
measures: no payout, price, XP, level or call is changed by it, and it shows nothing to other
players. In Studio it sends nothing unless the `MetricsDebug` attribute is set on
ServerScriptService (then it also prints each event, for checking).

| Your measure | How it's logged |
|---|---|
| Time to each level | `LevelMinutes` (minutes of play, all visits, when each level is reached); the `Levels` funnel; progression events |
| Average assignment time | `JobSeconds` (accept → paid), `JobWorkSeconds` (arrive → work done), by job and quality |
| Artificial waits | `JobWaitSeconds`: seconds held after the work was done, by job |
| Earnings per hour | Economy sources by job (pay, tip, route), and `SessionCash` with `SessionMinutes` |
| Acceptance and declines; popular jobs | `CallAnswer` by job and Accepted / Declined / Missed |
| Equipment and vehicle purchase timing; spending | Economy sinks: the shop as SKU, the item and the level as fields |
| Training and certification | `CourseStarted`, `CourseDropped`, `CourseFinished`, `Certified`, by skill |
| Community participation | `EventJoined`, `EventFinished`, by event |
| Session length; retention | `SessionMinutes`, `SessionJobs`; `DaysAway` on returning; Roblox's own retention charts |
| Where players stop | The `Levels` funnel (each level once per player) and Roblox's onboarding funnel for new players (joined, first call, first job, Levels 2 and 3) |

- New save fields (filled in automatically for existing players, nothing else changes):
  `Stats.PlaySeconds` and `LastSeenTime`.
- The shops hold 115 items, over Roblox's 100 SKUs, so the SKU is the shop and the item is a field.
- `Util/EconomyModel` reproduces the audit (Intermediate: Level 10 at 80:05, $3,355) and is tested.
  - **2026-12-15:** the model now gives 77:53 (same $3,355), because two call-card time estimates were shortened to what playtests measured: Grounds Gardening 180 → 75 s, Full Grounds Gardening 300 → 150 s. Pay and XP are unchanged. Live in version 526 (published 2026-12-15, with Server Authority still off).

**Correction to the proposal (section 3): cherry-picking.** The audit only checked Levels 9–10 for
an experienced player. The tested model now checks every level and profile, accepting only the 3
best-paid jobs per minute:

| Level | Beginner | Intermediate | Experienced |
|---:|---:|---:|---:|
| 4–6 | −5% to 0% | −15% to −11% | −24% to −18% |
| 7 | **+9%** | −5% | −16% |
| 8 | **+20%** | +4% | −9% |
| 9 | **+17%** | +1% | −12% |
| 10 | **+12%** | −3% | −16% |

- A slow beginner earns 9–20% more at Levels 7–10 by declining the long jobs (Grounds Gardening,
  Grounds Mowing, Full Grounds Gardening). Intermediate and experienced players gain at most 4%.
- It's the same pay-per-minute unevenness as section 2, seen from the player's side. **Nothing is
  changed:** your rule is to measure first. `JobSeconds` will show whether real players take that
  long; P3's "raise only" option would remove the gap. A test makes sure it never gets wider.

### 10.2 results

- **Course focus** is in `CallService`, using `Calls.focusOffers`. It chooses only among the offers
  every existing rule allows (level, customer requirements, reservations, cargo, call safety). If
  nothing in the course's skill is free, every offer stays, so focus never stops a call ringing.
  - Tested: 47–53% of calls build the course's skill for Automotive Care, Animal Care, Landscaping
    and Logistics. Customer Service, which every job gives, is unchanged.
  - Studio: 3 of 9 calls were car washes during the Automotive Care course (about 0.4 expected
    without it). With 0 stars no car wash customer would call (both need 1 star), and focus
    correctly fell back to other work.

### 10.3 results

- **`Config/Retention`:** a fixed rotation of all seven skills, one a day, so each comes round weekly.
  The day changes at midnight UTC on every server at once (7 pm US Eastern).
- **`JobService`:** after the quality bonus, a finished job that builds the featured skill gets
  +25% skill XP in that skill, rounded up. Pay, tips, regular XP, other skills and the course
  rules are unchanged, and there's nothing to claim.
- **The Skills app's My Skills tab** shows "Today's featured skill" with the bonus and the hours
  until the next one. The text says every skill has its day each week, "so there's nothing to
  miss".
- **Analytics:** `FeaturedSkillJob` (extra skill XP, by skill and job).
- **Studio:** today's skill is Logistics. A perfect Hardware Delivery gave 38 Logistics skill XP
  (20 × 1.5 for quality + 8 featured); pay $45 and 20 XP were unchanged. The card showed on the
  phone.

### 10.4 results

- **Three goals a week,** the same for everyone, on the Community Board's weeks (Monday 00:00
  UTC). One goal comes from each slot, in turn:

| Slot | Goals (one each week) |
|---|---|
| Work | Finish 8 / 10 / 6 assignments |
| Quality | Excellent or better on 3 / Perfect on 2 / Excellent or better on 4 |
| Community and growth | Take part in a community event / 2 assignments for a training course or in the day's featured skill / 2 in the featured skill |

- **Counted only from what the server already confirms once:** a finished, paid assignment; an
  assignment counted toward a course; a community event finished and rewarded.
  - Each job counts at most once per goal, by its own key, so a featured job that also counts for a
    course can't count twice.
- **Finishing all three in a week:**
  - the week counts toward a **"Weekly goals: N weeks completed"** emblem on the public profile
    (People app);
  - the next piece on a reward track of **existing shop items** is given, skipping any already
    owned: Sunglasses, Potted Fern, Beanie, Skyline Print, Canvas Backpack, Floor Lamp. That's
    cosmetic only, given like the Level 10 cap: owned, never put on for you.
  - Both happen once per week, in the same save change.
- **No streaks.** An unfinished week just ends; completed weeks and gifts are never taken away. No
  cash, XP or skill XP.
- **Shown on the Community app's Events tab,** as a "Weekly goals · optional" card: progress, the
  gift, the days left and "nothing is lost if a week ends unfinished". Toasts use the existing
  career toast. New save field: `Goals` (filled in automatically).
- **Analytics:** `WeeklyGoalDone` by goal.
- **Studio:** this week's goals were Finish 8, Excellent on 3, and a community event.
  - 8 test jobs (3 perfect, 5 at 90%) finished the first two; the 90% jobs correctly didn't count
    as Excellent.
  - An Evening Social finished the third.
  - The gift (Sunglasses) was given once and couldn't be bought again ("You already own this").
  - The profile showed 1 week, and the Community card showed all three ✅.

### 10.5 results

Nothing here changes gameplay. A test checks that no service or phone app reads the framework yet.

**1. The Westbridge economic framework: `src/shared/Config/Economy.luau`** (all numbers Proposed,
set from real play when Westbridge is designed)

- **Income bands.** The expected hourly income at each level is the unit everything else is priced
  in.
  - Maplewood's bands are the model's estimates from the real configs: Level 10 is about $3,400 an
    hour.
  - Westbridge targets run from $4,500 at Level 11 to $9,000 at Level 20.
- **Prices in hours of play** at the level each opens. The framework covers every entity the
  approval lists:

| Entry | Opens | Hours at that level | Price range |
|---|---:|---:|---:|
| Advanced training (Maplewood's courses stay free) | 11 | 0.5–1 h | $2,500–4,500 |
| Compact car | 12 | 4–6 h | $20,000–30,000 |
| Pickup truck | 13 | 6–8 h | $33,000–44,000 |
| Cargo van | 13 | 8–10 h | $44,000–55,000 |
| Commercial equipment (each) | 13 | 1–3 h | $5,500–16,500 |
| Private apartment | 14 | 10–14 h | $60,000–84,000 |
| Specialized certification | 14 | 1–2 h | $6,000–12,000 |
| Business registration (with a free business bank account) | 15 | 6–8 h | $39,000–52,000 |
| Recruiting an employee | 16 | 2–3 h | $14,000–21,000 |
| Commercial contracts and competitive bids | 17 | free | paid per job |
| Townhouse | 17 | 18–24 h | $135,000–180,000 |
| A second business | 18 | 6–8 h | $48,000–64,000 |
| Residential property | 19 | 25–35 h | $212,500–297,500 |
| Recurring service agreements | 19 | free | paid per visit done |
| Business expansion | 20 | 10–15 h | $90,000–135,000 |

- **Maplewood money keeps its value.** Ten hours of Level 10 play (about $34,000) buys a real first
  goal, but never the first three (tested). Nothing is taken away, and there's no cash cap.
- **Commercial assignment pay** = the level's rate × the job's real length × a cargo factor (Small
  1.0, Medium 1.15, Large 1.3).
  - A 5-minute Level 11 job pays about $469 small and $609 large.
  - Bigger vehicles pay back through bigger jobs, never a multiplier on all pay.
- **Employees:**
  - each is paid 60% of each assignment **they finish**, and nothing while idle, so hiring can
    never lose money;
  - the owner's income is capped by the work available, so adding employees can't compound
    (tested).
- **Contracts:**
  - no deposits;
  - paid per job;
  - leaving a contract just ends it;
  - a missed visit on a service agreement is simply unpaid;
  - bids must be 80–120% of the standard pay, so there's no undercutting or gouging.
- **Business bank accounts:** separate from the owner's, with free transfers both ways, no interest
  or fees, and always private.
- **Several professions and several businesses** are allowed.
- **Deferred, as fields that are off and need your approval:**
  - fuel, maintenance, insurance, financing, rent and idle wages (all $0);
  - offline income.
- **Banked XP (Proposed, already in the roadmap):** XP earned at a district's cap can take a player
  to the next district's first level, never further. Lifetime XP keeps all of it.

**2. The Robux framework:** [ROBUX_FRAMEWORK.md](ROBUX_FRAMEWORK.md)
- Cosmetic first, but not locked to cosmetics. It lists the possible products, what's deferred,
  six rules every product must pass, what's already in place (the `currency` field, and cash can't
  buy a Robux item) and what purchases will need.
- Nothing is sold.

**3. The security review:** [SECURITY_REVIEW.md](SECURITY_REVIEW.md)
- What's already server-authoritative.
- A duplicate-reward and repeated-claim review covering jobs, achievements, events, courses, the
  featured skill, weekly goals and the Welcome Back proposal.
- The speed-hack weakness and its real impact: mainly more jobs an hour from faster travel.
- The movement plan for Milestone 11, before Westbridge:
  - Roblox's **Server Authority**, which blocks speed and fly hacks in the engine and uses the
    server's own speeds, so bicycles, Fitness and vehicles are never flagged;
  - **it needs StreamingEnabled on (your approval)** and a full regression pass;
  - the fallback is server-side speed and teleport checks.

## Awaiting your approval (not built)

### Welcome Back: proposal

| | Proposed |
|---|---|
| Who | A player returning after **3 days or more** away (`LastSeenTime`, measured since 10.1). Not on a first visit. |
| Bonus | **+25% regular XP** (not cash, not skill XP) on finished assignments |
| How long | The **next 5 finished assignments**, with no timer, so there's no rush. It doesn't carry into a second bonus. |
| How often | At most once in any 7 days |
| Same for any absence | 3 days or 3 months away gives the same bonus, so staying away longer never earns more |
| What it's worth | About 1¼ assignments' XP in total. Never worth staying away for: 3 days of not playing would cost far more. |
| Level 10 players | It still applies; regular XP past Level 10 is the banked XP the roadmap's rule already covers. It doesn't count toward any leaderboard. |
| Shown | A line on the Grind Line app ("Welcome back: +25% XP on your next 5 jobs") and on the job reward card. Optionally a "welcome back" text from the player's most-visited customer (existing Messages app). |
| Estimate | 2–3 hours, plus tests and a Studio check |

### Preferred Work: evaluation and estimate

- **What it would be:** an optional setting on the Skills app's Career tab: "Preferred work:
  Landscaping" (any of the seven skills) or "No preference" (the default). It can be changed or
  removed at any time, and it doesn't expire.
- **Effect:** the same mechanism as course focus. A share of calls go to the preferred skill's jobs,
  within every call rule, and the rest stay other work.
  - Recommended share: **40%**, below a course's 50%, so a course still noticeably helps.
  - While a course is on, the course's skill takes priority (one focus at a time, never stacked).
- **Why it's safe:** pay, XP and skill XP are unchanged; it only chooses among allowed calls.
  Players who prefer a well-paid skill still get the long jobs half the time.
- **Estimate: 3–4 hours.**
  - server rule (reusing `Calls.focusOffers`) and a save setting: about 1 hour;
  - the Career tab row with a skill picker (reusing the Skills app's cards): about 1.5 hours;
  - tests, Studio check and docs: about 1–1.5 hours.

**Found since (2026-12-13): the car wash's minimum time is an artificial wait.**
- You noticed that after finishing a car wash you wait for the job to end. Measured in Studio:
  - a fast, legitimate lap of the car (walking speed, about the tool's own reach, "Next step" at
    85%) finished all three steps in 12–21 seconds;
  - the job was then held on "Finishing up…" until its 35-second minimum (`minSeconds`), a wait
    of 14–23 seconds.
- The minimum stops auto-clickers and must stay in some form. Without it, a script standing by the
  car could finish in a second or two.
- **Done 2026-12-13 (your decision):** the Car Wash minimum is now 10 seconds (was 35). Pay, XP
  and skill XP are unchanged. Retested in Studio: the work took 27.7 s and the job was paid 0.4 s
  later.
- **Phase 10.1** records, for every finished job, how long the player was held after the work was
  done. If other jobs show the same wait, their minimums come to you with the data. Minimums aren't
  payouts or thresholds, but they're changed only with your approval, as this one was.

**Aim:** check that Maplewood's economy and progression hold up, fix what doesn't with the
smallest changes, add gentle reasons to come back, and set the economic rules Westbridge will be
built on. Then move on to Westbridge.

**Ground rules (yours):** no rebirths, no mandatory daily tasks, no progress resets, no penalties for
being away, no unnecessary grinding and no pay-to-win. No Robux purchases are built.

## Contents

1. [How the numbers were found](#1-how-the-numbers-were-found)
2. [The audit: what Maplewood costs and pays today](#2-the-audit-what-maplewood-costs-and-pays-today)
3. [Earnings per hour](#3-earnings-per-hour)
4. [Time to Level 10](#4-time-to-level-10)
5. [Skill levels and certifications](#5-skill-levels-and-certifications)
6. [Can players afford equipment, the bicycle and cargo?](#6-can-players-afford-equipment-the-bicycle-and-cargo)
7. [Money after Level 10, exploits and inflation](#7-money-after-level-10-exploits-and-inflation)
8. [Proposals](#8-proposals)
9. [Decisions for you](#9-decisions-for-you)
10. [Phases, time and affected systems](#10-phases-time-and-affected-systems)
11. [Not in Milestone 10](#11-not-in-milestone-10)

## 1. How the numbers were found

- **The audit reads the real config files** (`Config/Jobs`, `Items`, `Lifestyle`, `Cargo`,
  `Deliveries`, `DogWalks`, `Quality`, `Skills`, `Levels`, `Calls`). Every price, pay and XP figure
  below is what the game uses today.
- **Earnings and pacing come from a model**, the same approach as the Phase 7.1 pacing model
  (`Util/Pacing`): the expected value of a job when the player takes every call. **It isn't real
  play.** Session 4 of the testing guide (real pacing) hasn't been done yet, and Studio can't
  measure it (the test bot can't finish indoor jobs).
- **Three player profiles:**

| Profile | Time between jobs (call, travel, reward card) | Work speed | Quality | What that means |
|---|---|---|---|---|
| Beginner | 90 s | 25% slower than the estimate | 88% | no tip; skill XP ×1 |
| Intermediate | 60 s | the estimate | 95% | 10% tip; skill XP ×1.25 |
| Experienced | 45 s | 20% faster (Pro tools, bicycle) | 100% | 20% tip; skill XP ×1.5 |

- **Limits of the model:**
  - Job lengths are each job's `estimatedSeconds`, not measured times.
  - Calls are treated as evenly spread over the jobs open at the player's level. The real game
    offers recently offered job types a little less often.
  - Running Club XP and lifestyle purchases are left out.
- Phase 10.1 makes the model a permanent, tested part of the code and adds real measurements from
  the published game (proposal P1).

## 2. The audit: what Maplewood costs and pays today

### Jobs (23 job types)

Pay is the base pay. Tips add 10% at 95–99% quality and 20% at 100%. "$/min" is pay divided by the
estimated work time plus 60 s between jobs.

| Level | Job | Pay | XP | Est. work | $/min | Skill XP (base) |
|---|---|---:|---:|---:|---:|---|
| 1 | Garden Cleanup | $50 | 25 | 90 s | $20 | Landscaping 25, Customer Service 5 |
| 1 | Grocery, Hardware, Threads Delivery | $45 | 20 | 60 s | $22 | Logistics 20, CS 10 |
| 1 | Floor Sweeping | $45 | 20 | 45 s | $25 | Cleaning 20, CS 5 |
| 1 | Grounds Cleanup | $50 | 25 | 60 s | $25 | Cleaning 25, CS 5 |
| 2 | Lawn Mowing | $75 | 35 | 90 s | $30 | Landscaping 35, CS 5 |
| 2 | Car Wash | $100 | 45 | 120 s | $33 | Automotive Care 45, CS 5 |
| 3 | Dog Walking | $100 | 45 | 115 s | $34 | Animal Care 45, CS 5 |
| 4 | Group Dog Walk | $125–$175 (by dogs) | 55–75 | 130 s | $39 | Animal Care 55, CS 5 |
| 4 | Window Cleaning | $125 | 55 | 100 s | $46 | Cleaning 30, Property Maintenance 25, CS 5 |
| 5 | Threads and Grocery Route (2 packages; 3 from L7) | $90 ($135) | 40 (60) | 70 s | $41 | Logistics 40, CS 15 |
| 5 | Leaf Blowing | $150 | 65 | 90 s | $60 | Landscaping 65, CS 5 |
| 6 | Hardware Route (2; 3 from L8) | $100 ($150) | 45 (65) | 75 s | $44 | Logistics 40, CS 15 |
| 6 | Grounds Gardening | $175 | 75 | 180 s | $43 | Landscaping 75, CS 10 |
| 6 | **Apartment Cleaning** | $175 | 75 | **60 s** | **$87** | Cleaning 75, CS 5 |
| 7 | Grounds Mowing | $225 | 95 | 210 s | $50 | Landscaping 95, CS 10 |
| 7 | **Fence Painting** | $200 | 85 | **60 s** | **$100** | Property Maintenance 85, CS 5 |
| 8 | **Pressure Washing** | $250 | 100 | **75 s** | **$111** | PM 70, Cleaning 30, CS 5 |
| 9 | Full Grounds Gardening | $400 | 160 | 300 s | $66 | Landscaping 160, CS 10 |
| 9 | **House Cleaning** | $300 | 120 | **90 s** | **$120** | Cleaning 120, CS 5 |
| 10 | Main Street Route (4 packages) | $225 | 100 | 130 s | $71 | Logistics 90, CS 25 |

**Findings:**
- **XP is consistent:** about 0.4–0.45 XP per $1 of pay on every job.
- **Pay per minute isn't.** From Level 6 the four short jobs (in bold) pay about twice as much per
  minute as the long ones opened at the same level. Full Grounds Gardening ($400 for 5 minutes)
  earns about half as much per minute as House Cleaning ($300 for 1½ minutes). Players who notice
  will feel the big jobs are a bad deal. **This rests on estimated times**, so it's measured
  before anything changes (P1, P3).

### Prices

| What | Items | Prices | Opens | Total |
|---|---|---|---|---:|
| Professional equipment (Pro tier; Standard tools are free) | 9 | $150–$600 | Levels 2–9 | $2,900 |
| Cruiser Bicycle | 1 | $300 | Level 5 | $300 |
| Cargo: Front Cargo Basket, Rear Rack and Panniers | 2 | $100 each | Levels 5 and 7 | $200 |
| Clothing (Threads) | 10 | $35–$200 | Levels 2–10 | $865 |
| Accessories (one given at Level 10: the cap) | 6 | $0–$120 | Levels 2–10 | $260 |
| Furniture: three collections of 12 (one piece per spot in the studio) | 36 | $25–$300 | Levels 2–10 | $1,595 a collection |

- **Pro equipment makes jobs quicker, never better paid** (pay and XP don't depend on tools). The
  bicycle makes travel quicker and opens delivery routes; cargo adds packages per route.
- **A complete set for one player:** every tool, the bicycle and cargo ($3,400), one furnished
  studio ($1,595), the whole wardrobe ($865) and the accessories ($260): **$6,120.**
- Every item is in cash; lifestyle items already carry a `currency` field, ready for Robux-only
  items later.

## 3. Earnings per hour

Pay plus tips, accepting every call:

| Level | Beginner | Intermediate | Experienced |
|---:|---:|---:|---:|
| 1 | $1,000 | $1,520 | $2,120 |
| 3 | $1,190 | $1,780 | $2,490 |
| 5 | $1,510 | $2,250 | $3,150 |
| 7 | $1,860 | $2,770 | $3,860 |
| 9 | $2,250 | $3,330 | $4,640 |
| 10 | $2,300 | $3,400 | $4,730 |

- **Income doubles from Level 1 to Level 10, and skill roughly doubles it again.** An experienced
  player earns about twice what a beginner earns at the same level. That gap comes from skill
  (speed and quality), not from purchases, which is the right shape.
- **Cherry-picking doesn't pay** for an experienced player. A Level 9–10 player who declines
  everything except the three best-paid jobs per minute makes about $4,000–4,100 an hour, against
  about $4,700 for taking every call, because each decline costs about 25 seconds (the 20-second
  wait and the ring). Declining costs no stars, and that's fine. *(Corrected in 10.1: a slow
  beginner does gain 9–20% at Levels 7–10. See "10.1 results" at the top.)*

## 4. Time to Level 10

Target: **about 30–60 minutes** (your brief; the roadmap says "about 1 hour").

| Profile | Level 5 | Level 10 | Jobs | Cash earned by then |
|---|---:|---:|---:|---:|
| Beginner | 31:51 | **108:17** | 33 | $3,040 |
| Intermediate | 23:26 | **80:05** | 33 | $3,360 |
| Experienced | 18:14 | **62:25** | 33 | $3,650 |

- **Every profile is over the target.** Even the experienced player takes slightly over an hour.
- **Levels 6–9 are the slow part:** they take about 60% of the time.
- **Options** (model figures, same three profiles):

| `XP_TO_NEXT` (levels 1→2 … 9→10) | Total XP | Beginner | Intermediate | Experienced | Cash by Level 10 (Intermediate) |
|---|---:|---:|---:|---:|---:|
| Today: 25, 60, 90, 120, 150, 180, 210, 240, 270 | 1,345 | 108 min | 80 min | 62 min | $3,360 |
| A, gentle: 25, 60, 80, 100, 120, 140, 160, 180, 200 | 1,065 | 87 min | 64 min | 50 min | $2,650 |
| B, to the target: 25, 50, 70, 85, 100, 115, 130, 145, 160 | 880 | 73 min | 54 min | 42 min | $2,190 |

- **Recommendation: B.** It puts the intermediate player inside 30–60 minutes and the experienced
  one well inside. A beginner still takes about 73 minutes, which is fine for someone learning.
  - **Nobody loses anything.** Levels come from total XP, so a player below Level 10 moves up.
    Nobody moves down, and Level 10 players are unaffected.
  - **Less cash at Level 10** ($2,190 instead of $3,360 for the intermediate player). Section 6
    shows the tools and bicycle are still affordable soon after.
- Real session timings (P1) can confirm it before or after the change. B is a one-line change that
  can be reversed.

## 5. Skill levels and certifications

Skill XP by Level 10, with today's curve:

| Skill | Beginner | Intermediate | Experienced |
|---|---|---|---|
| Landscaping | 389 (L2) | 487 (L2) | 584 (L3) |
| Cleaning | 265 (L2) | 332 (L2) | 398 (L2) |
| Logistics | 281 (L2) | 352 (L2) | 422 (L2) |
| Customer Service | 243 (L2) | 304 (L2) | 365 (L2) |
| Animal Care | 173 (L1) | 216 (L2) | 259 (L2) |
| Property Maintenance | 130 (L1) | 162 (L1) | 195 (L1) |
| Automotive Care | 99 (L1) | 124 (L1) | 149 (L1) |

- **Courses and certificates come after Level 10.** That's intended: a course needs skill level 3
  and a certificate level 5. They give Maplewood a purpose after the player reaches Level 10.
- **After Level 10, hours of play to reach skill level 5** (the certificate):

| Skill | Taking every call (Intermediate) | Focusing on the skill (declining other calls) |
|---|---:|---:|
| Landscaping | 3.2 h | 1.5 h |
| Cleaning | 4.8 h | 1.6 h |
| Logistics | 5.4 h | 1.9 h |
| Property Maintenance | 8.0 h | 2.0 h |
| Customer Service | 7.4 h | 7.4 h (every job gives it) |
| Animal Care | 14.5 h | 3.5 h |
| **Automotive Care** | **32 h** | **6.3 h** |

- **Two skills are starved.**
  - **Automotive Care** has one job (Car Wash) out of 23. A player focusing on it declines about
    22 calls per car wash.
  - **Animal Care** has two jobs (Dog Walking and Group Dog Walk).
- **Customer Service gets only 5–25 XP a job.**
- **Skill level 10 (10,000 XP) is a long-term goal:** 3–9 hours for the well-served skills when
  focusing, 20–40 hours for Animal Care, Automotive Care and Customer Service. As a recognition
  goal with no gameplay attached, that's acceptable, but Automotive Care is clearly out of line.
- **The certification requirements themselves are sound:** level 5, the course, 90% average over at
  least 5 rated jobs. The 90% bar matches what an intermediate player already does (95%).
- **Recommendation (P4):**
  - **Keep the thresholds and requirements.**
  - **Fix the reach of the thin skills without new pay:** while a course is active, about half of
    calls are for the course's skill ("course focus").
  - **Add Automotive Care and Animal Care work in Westbridge,** where the roadmap already plans
    automotive detailing and pet care.

## 6. Can players afford equipment, the bicycle and cargo?

Cash earned (before spending) when each item opens, Beginner / Intermediate, today's curve:

| Item | Price | Opens | All tools, bike and cargo opened so far | Earned by then |
|---|---:|---:|---:|---:|
| Pro Gardening Kit | $150 | L2 | $150 | $53 / $59 |
| Car Detailing Kit, Wide-Deck Mower | $200, $250 | L3 | $600 | $183 / $203 |
| Multi-Dog Leash | $250 | L4 | $850 | $379 / $419 |
| Cruiser Bicycle, Front Cargo Basket, Pro Squeegee | $300, $100, $250 | L5 | $1,500 | $644 / $711 |
| Pro Leaf Blower | $350 | L6 | $1,850 | $978 / $1,080 |
| Rear Rack and Panniers, Pro Vacuum | $100, $400 | L7 | $2,350 | $1,382 / $1,526 |
| Pro Paintbrush | $450 | L8 | $2,800 | $1,859 / $2,052 |
| Pro Pressure Washer | $600 | L9 | $3,400 | $2,410 / $2,659 |

- **Useful purchases are affordable during normal progression.** A player who buys the bicycle and
  basket first has them at about Level 5–6. Players choose which tools matter to them, and
  everything is owned about 20–30 minutes after Level 10.
- **With curve B** the bicycle still comes at about Level 5–6: an intermediate player has earned
  $554 by Level 5 and $800 by Level 6 (against $711 and $1,080 today). The basket and panniers are
  cheap, and cargo is reachable when it opens.
- The Phase 7.1 model agrees: a balanced buyer owns every tool after about 100 minutes; a
  tools-first buyer after about 87.
- **Recommendation: no price changes in Maplewood.** One optional tweak (D6): the Pro Gardening
  Kit opens at Level 2, when the player has earned about $55 of its $150, so the shop shows
  something nobody can buy for a few minutes. Leave it (a goal to save for) or move it to Level 3.

## 7. Money after Level 10, exploits and inflation

### The main risk: nothing left to spend on

- After Level 10 a player earns **$2,300–4,700 an hour** and has bought everything in about 1–2
  hours.
- From then on, cash only piles up. A player who keeps playing for 3–15 hours after Level 10 would
  hold about **$10,000–50,000** by the time Westbridge opens.
- **Why it matters:**
  - if Westbridge's first prices are set as though players arrive with nothing, long-time players
    will skip its early goals;
  - if prices are set for the rich, new players can't afford anything.
- **The fix is in Westbridge's design, not in taking money away.**
  - Prices are anchored in hours of play at the level (section 8, P7).
  - There are a few aspirational purchases: vehicles, a business and private property.
  - No taxes, upkeep, decay or penalties on Maplewood savings.

### Exploit and abuse review

| Risk | Today | Proposal |
|---|---|---|
| Dev actions (set level, cash, skill XP) reachable in the live game | ✅ Connected only when `RunService:IsStudio()` | none |
| A job paying twice | ✅ The job is removed before payment; one finish per job | none |
| Faking work (clearing spots from afar or too fast) | ✅ The server checks reach, rate and a minimum time for every spot | none |
| Speed or teleport hacks shortening travel or winning delivery time tips | ⚠️ Deliveries have a minimum time; movement isn't server-authoritative | Evaluate Roblox's **Server Authority** before Westbridge vehicles (it blocks speed and fly hacks); not in Milestone 10 |
| Cherry-picking calls | ✅ Not profitable (section 3) | Course focus (P4) and the featured skill (P6) must keep it unprofitable; tested |
| Quit-and-redial loops | ✅ Star loss and growing waits after repeated quits | none |
| Buying without the cash or level | ✅ Checked on the server | none |
| Duplicating money across servers | ✅ ProfileStore session locking | none |
| Leaderboard farming | ✅ No rewards for placement; weekly writes only go up | none |
| Future: Robux bought as cash, trading, gifting | n/a | Never sell cash for Robux (P8); no trading or gifting in Milestone 10 |
| Future: business income and employees compounding | n/a | Built into the Westbridge rules (P7): employee pay is a share of the job; no offline income without your approval; hourly caps |

## 8. Proposals

### P1. Measure real play (Phase 10.1)

Studio can't measure real pacing, and testing session 4 is still open. Instrument the published
game with **AnalyticsService**, Roblox's built-in analytics (dashboards in Creator Hub; no
external services):
- **Economy events** for every cash source (job pay, tips, route pay) and sink (each shop
  category), so the dashboard shows money in and out by level.
- **A progression funnel** (Level 2 → Level 10) with time played, to see where players stall or
  leave.
- **Custom events** for each finished job: job, seconds from accepting to finishing, quality.
  They give real job lengths to replace `estimatedSeconds` in the model.
- This stays inside Roblox's limits: at most 10 funnels, 100 event names, 3 custom fields an event.

Also make the model permanent: `Util/EconomyModel` (built on `Util/Pacing`) with Lune tests. They
print the tables in sections 3–6 from the real configs, so every later price or pay change is
checked against the targets automatically.

### P2. Level-10 pacing

Adopt XP curve **B** (section 4). It's the only progression threshold change proposed.

### P3. Pay per minute (after real job lengths are in)

- **Rule:** each job's pay follows its real length, so pay per minute rises smoothly with the level
  and no job is a bad deal.
- **Recommended, "raise only":** pay goes up on the long jobs that are underpaid (Grounds Gardening,
  Grounds Mowing, Full Grounds Gardening, Garden Cleanup). No job's pay goes down, so no player
  ever sees a pay cut.
  - Cost: about 5–10% more income in Levels 6–10. It's covered by the Westbridge price anchoring
    (P7).
  - The exact new figures come to you for approval once real lengths exist (after P1, or from your
    session 4).
- **Alternative, "balanced":** raise the long jobs and lower the four short ones, keeping income per
  hour the same.

### P4. Skill progression

- **Keep** the skill thresholds (0 … 10,000) and the certification requirements. They become
  confirmed rather than provisional.
- **Course focus:** while a player is on a course, about half of their calls are for that skill's
  jobs (the rest stay random). It's a probability change only:
  - pay, XP and skill XP are unchanged;
  - other work stays open;
  - it ends with the course.
  - Effect: Automotive Care's course (3 car washes) takes about 17 minutes instead of about 3
    hours.
  - Course focus only starts once a player is enrolled. Reaching skill level 3 in a thin skill
    first is what the featured skill of the day (P6) is for.
- **Westbridge note:** plan Automotive Care and Animal Care assignments there. Automotive detailing
  and pet care are already on the roadmap's first-business list.

### P5. Affordability

No Maplewood price changes. D6 is the one optional tweak (the Pro Gardening Kit's level).

### P6. Reasons to come back, never obligations

All optional, all without streaks, missed-day penalties or anything that expires and is lost.
Existing hooks already help: the hourly Running Club, the Evening Social and the weekly Community
Board.

| Feature | What it does | Why it's safe |
|---|---|---|
| **Featured skill of the day** | One of the seven skills each day (a fixed rotation, so every skill comes round weekly). About 1 call in 4 is for it, and jobs in it give +50% skill XP; the Grind Line shows "Today: Automotive Care". On its day Automotive Care grows about 8 times faster (about 460 skill XP an hour instead of 54), so its course level is about an hour of play away. | No cash, so no inflation. It helps the thin skills. Missing a day costs nothing. |
| **Welcome back** | After 20+ hours away, the next 3 finished jobs give +50% skill XP (and +50% XP below Level 10). A short message from a regular customer. | It rewards coming back, never punishes being away. It doesn't stack or carry over. |
| **Weekly goals** | Three optional goals each week from a list, e.g. "Finish 3 jobs for returning customers", "Join a community event", "Earn 95% or more on 3 jobs". Each finished goal stamps a Community card; all three give a weekly badge on the profile. | Cosmetic and recognition only. No streak; an unfinished week just ends. |

- The bonus sizes and the rotation are kept in config, ready for **ConfigService** (Roblox's live
  configs). Later tuning and A/B tests then need no code change. Code defaults apply if a config is
  missing.

### P7. The economic framework for Westbridge (design and code foundations; no Westbridge content)

One reusable set of rules, in a new `Config/Economy` and the tested `Util/EconomyModel`:

1. **Income bands by level.** The expected hourly income at each level (Intermediate profile) is the
   unit for everything else.
   - Maplewood measures about $2,250 at Level 5 and $3,400 at Level 10.
   - Proposed Westbridge targets: about $4,500 at Level 11, rising to about $9,000 at Level 20.
   - Real data (P1) adjusts them.
2. **Prices in hours of play.** Every price is set as "hours at the level it opens", so Westbridge
   items cost the same effort whatever a player saved in Maplewood:

| Westbridge item (examples, Proposed) | Opens | Hours of play at that level | About |
|---|---:|---:|---:|
| Compact car | 12 | 4–6 h | $20,000–30,000 |
| Cargo van | 13 | 8–10 h | $45,000–55,000 |
| Business registration (owner-operated) | 15 | 6–8 h | $40,000–50,000 |
| First employee (hiring cost; wages from job income) | 16 | 2–3 h | $15,000–20,000 |
| Private property (first home of your own) | 18+ | 15–25 h | $120,000+ |

   - Maplewood savings shorten a goal, but don't skip several. Nothing is taken away.
3. **Commercial assignments:** pay = the level band's rate × real length × a cargo factor. Larger
   cargo needs larger vehicles, so vehicles pay back through bigger jobs, not through multipliers
   on all pay.
4. **Vehicles:** price, level, speed, cargo capacity, category and allowed assignments come from the
   existing `Vehicles`, `Cargo` and `Deliveries` configs.
   - **Operating costs** (fuel, maintenance, insurance, financing) are fields in the framework,
     defaulted to zero. Each needs your approval before it's switched on.
5. **Businesses** (one system, categories by profession):
   - a registration cost;
   - revenue from contracts and jobs;
   - expenses (employee pay and equipment);
   - profit to the owner.
   - **No offline income** until you approve it.
6. **Employees:**
   - each one's pay is a share of the jobs they finish (e.g. 60%), so a business can never lose
     money by hiring;
   - output per hour is capped by the jobs available, so income can't compound without limit.
7. **Contracts:**
   - recurring commercial work with a fixed number of jobs and a total;
   - paid per job finished;
   - no deposits that can be lost.
8. **XP past a district's cap:** the roadmap's proposed rule (section 10 there) becomes part of the
   framework: banked XP can take a player to Level 11 but no further.

Built in Milestone 10:
- the config shape and its defaults;
- the model's checks: price-to-hours, income bands, employee share, no compounding;
- the documentation.

Not built: Westbridge's content, vehicles, businesses, employees and contracts.

### P8. A fair Robux framework (written rules only; nothing sold)

**Principles:**
- Robux buys **looks and fun, never progress.** It never touches pay, XP, skill XP, levels,
  certifications, reputation or leaderboards.
- **No cash for Robux,** directly or as a "bonus".
- **No paid random items** (crates, spins, luck). That also avoids the PolicyService
  paid-random-item restrictions entirely.
- Everything that affects play stays buyable with cash. Robux-only items are cosmetic alternatives,
  never better versions.
- **Clear prices,** no countdown pressure, no "limited" fear-of-missing-out bundles aimed at
  children.

**Possible catalog** (all Proposed, later):

| Category | Examples | Type |
|---|---|---|
| Home | Robux-only furniture collections and wall art | Developer products or game passes per collection |
| Clothing | Designer Threads lines, seasonal outfits | Developer products |
| Bicycle and vehicle looks | Paint, baskets with patterns, bells | Developer products |
| Phone | Phone cases, wallpapers, ringtones | Developer products |
| Supporter pass | A name badge on the profile and a supporter outfit | Game pass |
| Private servers | Roblox's built-in private servers | Roblox setting |

- **Ready already:** items have a `currency` field and the Shopping app can show a Robux price.
- **Purchases later need:**
  - `MarketplaceService` with a receipt handler (`ProcessReceipt`), each purchase granted once;
  - a purchase history in the save;
  - age-appropriate wording;
  - a refund and restore process.
- **Free income from Premium Payouts:** Roblox pays for time spent by Premium players. It rewards
  making the game enjoyable, not monetizing it.

### P9. Exploit and inflation safeguards

- Tests in the economy model fail if:
  - cherry-picking ever beats taking every call;
  - a Westbridge price falls outside its hours-of-play band;
  - employee or contract income could compound.
- **Server Authority** is evaluated in the pre-Westbridge performance work (the roadmap's existing
  requirement), not in Milestone 10.

## 9. Decisions for you

| # | Decision | Recommendation |
|---|---|---|
| D1 | Instrument the published game with AnalyticsService (economy events, a Level 2–10 funnel, job length events) | Yes |
| D2 | Level-10 XP curve: today, A (gentle) or B (to the target) | **B** (25, 50, 70, 85, 100, 115, 130, 145, 160) |
| D3 | Pay per minute: "raise only" (no pay cuts) or "balanced"; figures to come after real job lengths | Raise only; figures for your approval later |
| D4 | Confirm skill thresholds and certification requirements as they are (no longer provisional); course focus (half of calls in the course's skill) | Confirm; yes to course focus |
| D5 | Retention: featured skill of the day, welcome back, weekly goals (any or all) | All three |
| D6 | Pro Gardening Kit: leave at Level 2 or move to Level 3 | Leave it (a goal to save for) |
| D7 | Westbridge framework: income bands, prices in hours of play, employee pay as a share, no offline income without approval, operating costs off by default | Approve the rules; the example prices stay Proposed |
| D8 | Robux framework principles (P8), nothing sold yet | Approve |
| D9 | Course price: courses stay free (they were free "until Milestone 10") | Free; Westbridge's advanced courses can have a cost |

## 10. Phases, time and affected systems

Times are development time for Claude. Each phase ends as usual: tests, Studio check, save,
commit, push, docs.

| Phase | What | Needs | Time |
|---|---|---|---|
| **10.1 Measurement and the model** | `Util/EconomyModel` and its Lune tests (sections 3–6 from the real configs); AnalyticsService economy events, the progression funnel and job length events; no gameplay change | D1 | 3–4 h |
| **10.2 Maplewood adjustments** | XP curve B; course focus; the confirmed thresholds; D6 if chosen. P3's pay figures come separately once real lengths exist. | D2, D4, D6 | 2–3 h |
| **10.3 Retention** | Featured skill of the day, welcome back, weekly goals (server rules, Grind Line and Community app lines, saves), values ready for ConfigService | D5 | 5–7 h |
| **10.4 Westbridge economic framework and Robux rules** | `Config/Economy` and model checks (bands, price-to-hours, employee share, no compounding, banked XP rule as a tested function); the Robux framework doc; no content | D7, D8 | 3–4 h |
| **10.5 Testing and closeout** | Lune, Studio (one and two players), the checklist's Part N and a guide session, the closeout | — | 2–3 h |

**Total: about 15–21 hours of development,** plus your published-game check of the analytics and
retention features. P3's pay figures can arrive during Westbridge work without holding it up.

**Affected systems:**

| Area | Files | Change |
|---|---|---|
| Levels | `Config/Levels` | XP curve (D2) |
| Calls | `CallService`, `Config/Calls` | course focus and the featured skill's call weight |
| Jobs and skills | `JobService`, `Config/Skills` | featured-skill and welcome-back skill XP bonus (pay untouched) |
| Analytics (new) | `Services/MetricsService` (new; it wraps Roblox's AnalyticsService), `JobService`, `InventoryService`, `ProgressionService` | events only |
| Retention (new) | `Services/RetentionService`, `Config/Retention`, `Util/Retention` (pure, tested); `Data/Template` (`Retention = { LastSeen, WelcomeJobs, Week, Goals }`) | new save fields with defaults; no migration risk |
| Phone | Grind Line (featured skill line), Community app (weekly goals card), profile (weekly badge) | display |
| Economy framework (new) | `Config/Economy`, `Util/EconomyModel`, tests | no gameplay effect |
| Docs | this plan, the roadmap, the checklist, the testing guide, the closeout | |

## 11. Not in Milestone 10

- Westbridge content: the district, commercial assignments, cars and vans, businesses, employees,
  contracts, private property.
- Any Robux purchase, game pass or developer product.
- Fuel, maintenance, insurance and financing (fields only, off).
- Rebirths, resets, mandatory dailies, streaks, penalties for being away.
- Pay changes before you approve the figures (P3).
- StreamingEnabled, lighting or shadow changes.

Outstanding checks from earlier milestones stay open and unchanged: the published-game,
persistence and physical-device checks of Milestones 7, 7A, 7B, 8 and 9 (including M-C4, the
certificate wall on a second player's own screen), and testing guide session 4 (real pacing),
which would also confirm D2.
