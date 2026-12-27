# Department 05, Business & Economy: status and framework plan

**State: Proposed, for Julie's review.**
- **Who wrote it:** Executive Development, 2026-12-19, because Department 05 has no session of its own.
- **Nothing is built from this document.**
- **What's confirmed:** business ownership is a requirement for the Level 30 launch (Julie,
  2026-12-19).
- **Not yet approved:** every design detail, cost, automation rule and unlock level below.

## 0. Julie's direction: Level 15 plants the idea of a business (2026-12-26)

Verbatim: "i also want 15 to start the process of becoming a business. for instance the HOA calls and says hey need all the
homes yards to be mowed. or the whole apt complex. or the gardening done plus mowing at the townhomes". Then, correcting
Executive Development's first reading: "but i dont want to syart a business at 15 i think that level 15 should be where we
start planting the idea of a business".

**Confirmed (Julie):**
- **No business starts at Level 15.** No registration, no fee, no company, no employees.
- Level 15 plants the idea, through bigger calls: one customer, such as a homeowners' association (HOA), asks for every yard,
  the whole apartment complex, or the townhomes' gardening and mowing together.

**Proposed (Executive Development), nothing approved or built:**
1. **Whole-property calls:** one call for a whole property, made of several short stops.
2. **Each stop is a normal job:** 70 seconds to 5 minutes, by the approved pay and XP framework, and paid when it's done.
3. **Progress is kept.** A player can stop after any yard and come back later.
4. **The first three:** the nine yards on Willow Crescent; the apartments' grounds and parking; the townhomes' beds and
   courtyard lawn.
5. **The idea is planted in what customers say,** for example "You do the work of a whole crew. Ever thought of starting your
   own company?" Only words: no button, no task, no menu.
6. **Who calls for the HOA** is Julie's choice: a new customer with a portrait, or one of today's.

**When a business really starts: Level 17 (Julie, 2026-12-26: "it could happen in 17").** Julie said "could", so it's the
working target, to be confirmed with the Level 17 plan. It replaces the outline's "15 start a business". What was outlined
for 16 to 20 (first employee, contracts, more vehicles, recurring contracts, the business milestone) is laid out again after
it, for Julie to approve. **Proposed for Level 16:** whole-property work grows, and customers bring the idea up more often.

**Level 16 and the helper (Julie, 2026-12-26).** On the Level 16 row above (more whole-property work, hints more often) and
hiring, verbatim: "yes i like that for level 16 and when we hire a helper it will be for robux in level 15 otherwise you have
to wait until level 16 or 17 and pay alot of cash for the helper".
- **Confirmed:** Level 16 as proposed; a helper can be hired for Robux from Level 15, or for a lot of cash from a later level.
- **Open:** whether cash opens it at 16 or 17; both prices; what the helper does.
- **Proposed:** it's the same helper either way, hired once and kept for good, working beside the player on whole-property
  jobs, so the work goes faster. The pay and XP of a job don't change. Cash opens it at 16, because that's where the bigger
  jobs grow, and a business starts right after. A helper at 15 is a person who helps out, not an employee: no company yet.
- **It's an exception to the Robux rules** (docs/gameplay/ROBUX_FRAMEWORK.md, rules 1 and 2, and "time savings" on the
  never-sold list): the first Robux item that helps with work. Nobody needs it to progress, and cash buys the same one later.
  No product is created and no price is set without Julie's yes.

**Decided (Julie, 2026-12-26, later the same evening; replaces the open points above).** Verbatim: "3. yes 199 robux level 15
and 16 $15000 level 17. 5. Yes, about one in every ten calls unless you have a high score for landscaping then 2 out of 10
calls  6. yes i like this idea".
- **The helper** is a person who does a third of the work, on whole-property jobs only. The pay and XP of a job don't change.
- **199 Robux at Levels 15 and 16; $15,000 cash from Level 17.** So cash opens the helper at the same level as the business.
  The product isn't created or sold without a separate yes from Julie.
- **Whole-property calls:** about 1 in 10, or 2 in 10 with a high Landscaping skill (how high is Gameplay's to propose).
- **The caller** is a new property manager from **Fernway Property Care,** which is also the business in office B (site 23).
- **Level 17 needs care:** the helper's $15,000 and starting a business ask for the player's cash at the same time. The
  Level 17 plan has to price the start of a business with that in mind.
- **Fernway Property Care is the go-to for property work** (Julie, 2026-12-27: "langford and fernway can be the go to for mowing,
  landscaping, painting pretty much anything property mgmnt related"). So Mr. Langford is the natural first contract at Level 17.

## 1. Where Department 05 stands today

**Who works on it:** Julie is starting a Department 05 session (2026-12-19), with design work first.
Its starting brief is [DEPARTMENT_05_STARTING_BRIEF.md](DEPARTMENT_05_STARTING_BRIEF.md). Until it starts,
Executive Development keeps this plan.

**What already exists:**

| What | Where | State |
|---|---|---|
| The economic guidelines | [MILESTONE_10_PLAN.md](../gameplay/MILESTONE_10_PLAN.md), section 4 of the approved revisions | **Approved** 2026-12-13 |
| The framework's rules and starting numbers | `src/shared/Config/Economy.luau` (Milestone 10.5) | **Proposed** numbers; no game code reads it yet; the offline tests check its rules |
| The Enterprise Center's business desks | Desk 4: registration and licensing; desk 5: recruitment; desk 6: commercial contracts ([ENTERPRISE_CENTER_PLAN.md](../world/ENTERPRISE_CENTER_PLAN.md)) | **Built** (version 87); the desks have no function yet |
| The business bank and co-working | Westbridge site 25 | **Approved** location; not built |
| Registration and licensing as Career Center services | `src/shared/Config/CareerCenters.luau` | Listed; no function yet |
| Commercial vehicles | `src/shared/Config/Vehicles.luau` (the "Commercial" class) and T&L's vehicle library | Who owns a vehicle, the player or their business, is left to this plan |
| The Westbridge level outline | [MASTER_DEVELOPMENT_ROADMAP.md](../world/MASTER_DEVELOPMENT_ROADMAP.md): 15 start a business, 16 first employee, 17 multi-stop contracts, 18 more vehicle capacity, 19 recurring contracts, 20 the business milestone | **Proposed** |
| The long-term career steps | [MAPLEWOOD_ROADMAP.md](../world/MAPLEWOOD_ROADMAP.md): C5 advanced contracts, C6 business ownership, C7 employees | Direction only |

**The approved guidelines (2026-12-13), which this plan keeps:**
- prices come from realistic earnings and hours of play at each stage;
- money earned earlier keeps its value: no cash caps, forced spending, resets or inflation;
- employees' wages are tied to active work that earns money;
- offline income and recurring running costs wait until business ownership is designed;
- business accounting stays simple and enjoyable;
- players can follow several professions and, later, own several businesses.

**What doesn't exist yet:**
- a business in the player's save;
- any game code for businesses;
- any phone screen for them;
- employees, contracts, managers or business premises.

**What today's directive changes for this plan:**
- **Regular XP and cash are set independently.** `Config/Economy.luau` sets only cash, which fits,
  but no business payment may be used to work out XP.
- **No travel allowance and no new-customer bonus** in business work either.
- **Contract jobs have fixed payments,** with travel counted in the pay. The quality tips stay.
- **The rolling six-level window applies:** contracts and employee work come only from the owner's
  level and the five below it (proposed below).
- **The unlock levels in the outline are Proposed,** to be reviewed after Levels 11 and 12 are
  played.
- **Brookhaven is now Cedarbrook,** and its levels, 21–30, cover business expansion.

## 2. The reusable framework (Proposed)

There's **one business system, and each profession is a configuration entry.** Adding a profession
(cleaning, grounds care, vehicle care, logistics, catering, events and later ones) means adding its
entry, not building another ownership system.

**A profession's entry says:**
- which existing job types its business can take;
- which licence it needs, and which of the player's qualifications that licence asks for (for
  example, Class B for a freight business);
- the equipment and vehicle types it uses;
- its staff roles.

**A business, in the player's save:**
- its name (filtered by Roblox's text filter) and its profession;
- its licences;
- its own bank account;
- its premises;
- its staff;
- its assigned equipment and vehicles;
- its contracts;
- its business reputation.

The eight parts Julie listed:

1. **Registration and licensing** (Enterprise Center, desk 4).
   - Registering creates the business: the player names it and picks its profession.
   - Each profession's licence is a separate fee, and needs that profession's existing
     qualifications.
2. **Startup costs and finances.**
   - **Startup cost:** registration, plus the licence, plus the minimum equipment the profession
     needs.
   - **The business account:** separate from the player's Wallet. Moving money between them is
     free both ways, with no interest or fees, and private (already in `Config/Economy.luau`).
   - **The ledger:** a simple record of income, wages and purchases, shown as a business tab in the
     Wallet app.
   - **Running costs** (rent, fuel, maintenance, insurance) stay at $0 until Julie turns them on
     (decision 5).
3. **Customer contracts.**
   - A contract is a set number of jobs for one customer, for a total, paid as each job is
     finished.
   - There's no deposit, and leaving a contract simply ends it.
   - Bids must be 80–120% of the standard pay, so nobody can undercut or overcharge.
4. **Recurring commercial contracts.**
   - Scheduled visits, for example weekly window cleaning at Harvest Foods.
   - A missed visit is simply unpaid, and never blocks the customer (Westbridge's rule for missed
     calls).
5. **Employees and wages** (Enterprise Center, desk 5).
   - An employee is hired once and takes the business's jobs.
   - They're paid a share of each job **they finish** (proposed 60%) and nothing while idle, so
     hiring can never lose money.
   - The owner's income from staff can't grow past the work available, so it can't compound.
6. **Equipment and vehicle assignments.**
   - Equipment and vehicles are owned either by the player or by the business.
   - A business's equipment and vehicles can be assigned to an employee.
   - Business vehicles come from T&L's library, with the business's livery, and are kept in its
     fleet storage.
7. **Business managers.**
   - A manager is a promoted employee.
   - They accept recurring contracts, and assign staff, equipment and vehicles, so a larger
     business runs without the owner arranging every job.
   - Proposed for Cedarbrook's levels.
8. **Multiple locations and expansion.**
   - A business can take premises in the Business District or Commerce Park, then a second
     location in another district.
   - A player can also own a second business in another profession.
   - Each business keeps its own account.

**How it reuses what's built:**
- The jobs employees and contracts use are Level 11 and 12's job types.
- The pay rules are `Config/Economy.luau`'s.
- The desks are the Enterprise Center's.
- The vehicles and fleet are T&L's.
- The phone screens are the Wallet and Grind Line apps.

## 3. Economy (Proposed starting numbers)

The prices are **hours of play at the level each opens**, from `Config/Economy.luau`. They'll be
re-measured from real Level 11 and 12 play before anything is approved.

| Entry | Opens (Proposed) | Hours of play | Price range |
|---|---:|---:|---:|
| Business registration, with a free business account | 15 | 6–8 h | $39,000–52,000 |
| Recruiting an employee | 16 | 2–3 h | $14,000–21,000 |
| Commercial contracts and bids | 17 | free | paid per job |
| A second business | 18 | 6–8 h | $48,000–64,000 |
| Recurring service agreements | 19 | free | paid per visit done |
| Business expansion | 20 | 10–15 h | $90,000–135,000 |

The rules that go with them:
- **Employees** get 60% of each job they finish, and the owner keeps 40%.
- **Contracts:** no deposits, bids within 80–120%, and a missed visit is unpaid.
- **Running costs and offline income** are off ($0) until Julie decides (decisions 1 and 5).
- **Contract and employee jobs have fixed payments,** set per job like Level 11's.

## 4. Decisions for Julie when she reviews this plan

None of these blocks Level 11 or 12.

| # | Decision | Options | Recommendation |
|---|---|---|---|
| 1 | When employees work | **A:** only while the owner is in the game. **B:** offline too (offline income) | **A** (the approved guideline defers offline income) |
| 2 | Whether the owner gets XP from employees' jobs | **A:** none; the owner earns business reputation instead. **B:** a small share, set on its own | **A**: levels can't be bought by hiring |
| 3 | How employees appear | **A:** they work out of sight, and a summary shows their finished jobs. **B:** they're visible characters at the jobs | **A** first; B where phones can afford it |
| 4 | Players hiring other players | Later, after the multiplayer tests, or never | Later |
| 5 | Running costs (rent, fuel, maintenance, insurance) | Stay off until the housing and vehicle economies are set, or design them now | Stay off |
| 6 | The unlock levels | Keep 15–20 as outlined, or review them after Levels 11 and 12 are played | Review after |
| 7 | Who takes Department 05 | A Business & Economy session for design work only (no Studio), now; or Executive Development keeps it until Level 12 is playable | **Decided 2026-12-19:** Julie is starting a Department 05 session |

## 5. Build order (Proposed; completion-based)

1. **The business record in the save.** This needs a later save format. Julie's player-data
   safeguards apply before it's published, as they do for version 6.
2. **Registration and licensing** at desk 4, and the business account in the Wallet app.
3. **One-off contracts,** using Level 11 and 12's job types.
4. **Employees.**
5. **Recurring contracts.**
6. **Equipment and vehicle assignments,** with T&L's fleet storage.
7. **Managers.**
8. **Several locations and expansion.**

**Which departments it needs:**
- **Gameplay:** the job system and the rolling eligibility.
- **UI/UX & Phone:** the Wallet's business tab and the business screens.
- **T&L:** the fleet, liveries and qualifications.
- **World:** the Business District's premises and site 25.
- **QA:** the save and duplicate-reward checks.
