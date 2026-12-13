# Milestone 9 plan: professional skills and career foundation

**State: approved 2026-12-13, in progress.** Pay, XP, skill XP, reputation and job availability
stay exactly as they are: everything in Milestone 9 is recognition and qualifications. Numbers
marked *provisional* are rechecked in the Milestone 10 economy and progression review.

Roadmap: [MASTER_DEVELOPMENT_ROADMAP.md](../world/MASTER_DEVELOPMENT_ROADMAP.md), section 8
("Professional skills and careers") and section 11 (Milestone 9). Today's skills:
[PROFESSIONAL_SKILLS_REVIEW.md](PROFESSIONAL_SKILLS_REVIEW.md). Milestone 8:
[MILESTONE_8_CLOSEOUT.md](MILESTONE_8_CLOSEOUT.md) (approved as development complete; its
published-game, persistence and physical-device checks stay open).

## Progress

| Phase | What | State |
|---|---|---|
| 9.1 | Skill levels, the Skills app cards, level-up toast, profile levels, Skilled and Expert | Done (section 8) |
| 9.2 | Training Center courses | Done (section 9) |
| 9.3 | Certification Office, certificates, achievements | Done (section 10) |
| 9.4 | Career guidance and the reusable center architecture | Done (section 11) |
| 9.5 | Testing and the Milestone 9 closeout | Done ([MILESTONE_9_CLOSEOUT.md](MILESTONE_9_CLOSEOUT.md)) |

Each phase ends with automated and Studio tests, a save, docs, a commit and a push. Work stops for
your approval only on a major gameplay, economy or architecture decision. Milestone 10 doesn't
start until you've reviewed the Milestone 9 closeout.

## 1. The aim

Give Maplewood's seven professional skills somewhere to go before Westbridge: skill levels,
training, certifications and career guidance, built as reusable systems that Westbridge's
advanced work and the later business system extend rather than duplicate. It stays in Maplewood
and within player Levels 1 to 10.

What already exists and is reused:
- **Skill XP**: seven tracks (Landscaping, Property Maintenance, Cleaning, Automotive Care, Animal
  Care, Logistics, Customer Service), quality multipliers, and quality records per skill
  (`SkillStats`, with the last 20 whole-percent results).
- **The Skills app** (Level 10): Overview, My Skills and Career tabs.
- **The Community Center**, built for this: the **Training Center** classroom (north wing, the
  `CareerTraining` desk), the **Certification Office** (south wing, the `Certifications` desk), the
  **Career Opportunities** board in the lobby. The City Contracts desk is left for later.
- Milestone 8's profiles, achievements and Community Board.

## 2. Skill levels (approved)

- Each skill has **levels 1 to 10**, worked out from its saved skill XP. Nothing new is saved, so
  no existing player loses or resets anything.

| Level | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Skill XP | 0 | 200 | 500 | 1,000 | 1,750 | 2,750 | 4,000 | 5,500 | 7,500 | 10,000 |

  *Provisional* until the Milestone 10 review.
- **Recognition only:** a level gives no pay, XP or speed, and opens or closes no job. Training
  and certifications ask for levels.
- **Every skill grows on its own.** There's no career to choose and nothing is given up.
- **Built to go past 10:** `SkillLevels.THRESHOLDS` is a list and `SkillLevels.EXTENSIONS` adds
  levels above it. A later district (Westbridge) adds its levels there with no change to saves or
  to the code that reads levels. Maplewood's courses and certifications use levels up to 10.
- Shown in the Skills app ("Level 5" on each card and a bar with "979 XP to level 6"), on the
  public profile's top skills, and as a toast when a skill levels up.
- **Achievements:** "Skilled" (any skill at level 5, Silver) and "Expert" (any skill at level 10,
  Gold). Recognition only.

## 3. Training (the Training Center, approved)

- At the instructor's desk a player starts a **course** for a skill once that skill is at
  **level 3**. One course at a time; it can be dropped at any time at no cost.
- **Free** until the Milestone 10 review.
- A course is **supervised practice, not a quiz**: the next **3 finished assignments** that use
  that skill at **85% quality or better**. Lower-quality jobs simply don't count; nothing is lost.
- **Never in the way:** every job stays open during a course, and jobs in other skills are done
  and paid as usual. They just don't count toward it.
- Progress is **saved** (`Training`), so a course carries on in the next session.
- Finishing gives **"Trained: Landscaping"** (and so on), kept for good, shown in the Skills app
  and on the profile.

## 4. Certifications (the Certification Office, approved)

- At the testing desk a player is **certified** in a skill when they have:
  1. that skill at **level 5**;
  2. the course for it finished;
  3. at least **5 rated assignments** in that skill;
  4. an **average quality of 90% or more** over their most recent assignments in it (up to the
     last 20, already recorded).
- Every check is on the server; nothing to type. The certificate is issued at once, **permanent**:
  no fee, no expiry, can't be lost.
- Shown in the Skills app, on the public profile (a "Certified" badge per skill) and on the
  Certification Office's wall. A first certificate and "Certified in all seven" are achievements.
- **Any number of qualifications.** A player can be trained and certified in every skill.
- **No certified-only assignments in Maplewood.** Advanced assignments for certified players
  belong to Westbridge.

## 5. Career guidance (approved)

- The Skills app's Career tab gives **next steps from the player's own history**: the skills they
  actually use most (their interests) and where each stands. For example "Landscaping: 120 XP to
  level 4", "Animal Care: you can start the course", "Cleaning: average 88%, 90% needed to certify".
- **Never restricting:** suggestions only. Every job stays open; several professions can be
  followed at once; changing direction keeps every level, course and certificate earned.

## 6. The reusable center architecture (approved)

Training and certifications are data, not places, so a later district adds to them without
copying them:
- `Config/Qualifications`: one list of courses and certifications, each naming its skill, its
  tier and its requirements.
- `Config/CareerCenters`: the places that offer them. **Maplewood Community Center** (foundation
  tier: foundational training, basic certifications, career guidance). **Westbridge Enterprise
  Center** (provisional name) is listed as planned only: advanced training, specialized
  certifications, business registration, licensing, employee recruitment, commercial contracts.
  **Nothing in Westbridge, and no business ownership, is built in Milestone 9.**
- `Util/Qualifications.meets(data, requirement)`: one check that a later job, contract or business
  category names as a requirement.

## 7. Scripts and data

| New | Purpose |
|---|---|
| `Shared/Util/SkillLevels` | Pure: the thresholds, a skill's level and progress, level-ups. |
| `Shared/Config/Qualifications`, `Shared/Util/Qualifications` | Pure: the courses and certifications, their requirements, course progress, `meets`, career next steps. |
| `Shared/Config/CareerCenters` | The centers and what each offers. |
| `Server/Services/CareerService` | Level-up toasts; courses (enrol, count qualifying jobs through `JobService.onCompleted`, finish); certification; the desks' prompts. |
| `Client/Controllers/CareerController` | The toasts and the desk sheets. |

| Changed | Change |
|---|---|
| JobService | `onCompleted` also passes the job's skill award and whole-percent quality. |
| SkillsApp | Levels on the cards; the Career tab. |
| PublicProfile and PeopleApp | Skill levels, "Trained" and "Certified" on profiles. |
| Config/Achievements | Skilled, Expert, a first certificate, all seven. |
| Community Center (Studio) | Prompts at the two desks; names on the certificate wall. |
| Template | `Training`, `Trained`, `Certified` (added through Reconcile). |

Server-authoritative throughout; nothing typed by players; no new DataStores.

## 8. Phase 9.1: skill levels (done)

- `Util/SkillLevels`: `levelFor`, `progress`, `ofSkill`, `highest`, `raised`, `thresholds` (with
  `EXTENSIONS`).
- ProfessionalService adds each skill's level, the XP to the next and the bar's fraction to the
  Skills view.
- CareerService (new): after each confirmed finished job, any skill that went up a level gets a
  toast ("🌿 Landscaping is now level 5") and the achievement check runs. It never touches cash,
  XP, skill XP or stars (a Lune source check).
- The Skills app: "Level N" pills, a bar through the current level, "X XP to level N+1"; the
  Overview's strongest skills show their levels. The Career tab's "Skill levels: coming later" row
  is gone.
- Profiles: each top skill shows its level ("🌿 Landscaping · Level 5"). The profile key test now
  allows `level`, `trained` and `certified`, and still finds no cash or earnings.
- Achievements: Skilled and Expert (13 achievements in all).
- Studio-only `SetSkillXp` dev action ({ skill, xp }).
- The invitation reply for a busy player is now "Not this time", the same as a decline (your
  Milestone 8 decision).

Checks: Lune 250 passed. Studio: levels from saved XP (1,740 → level 4, 195 → level 1); a real
Gardening job at 95% raised Landscaping to 5 and Customer Service to 2, with both toasts and
Skilled unlocked once; the Skills app's Overview and My Skills screens drew as described; no new
errors.

## 9. Phase 9.2: Training Center courses (done)

- `Config/Qualifications`: a course and a certification for each of the seven skills, each naming
  its skill, tier ("Foundation") and center. Course names: Landscaping Fundamentals, Property
  Maintenance Fundamentals, Professional Cleaning Fundamentals, Automotive Care Fundamentals,
  Animal Care Fundamentals, Logistics Fundamentals, Customer Service Fundamentals.
- `Config/CareerCenters`: Maplewood Community Center (open, foundation tier, its two desks) and
  Westbridge Enterprise Center (planned only, no desks, its future services listed).
- `Util/Qualifications`: `canEnroll`, `enroll`, `drop`, `counts`, `recordJob`, `recent`,
  `certChecks`, `canCertify`, `certify`, `held`, `meets`. Pure and Lune-tested.
- Save data: `Training = { Course, Jobs }`, `Trained = { [id] = time }`, `Certified = { [id] =
  time }`, added for every player through the template.
- CareerService: a ProximityPrompt ("Training courses", E) at the Training Center's instructor
  desk opens the desk sheet. Starting a course needs the player at the desk; the server checks
  everything. After each confirmed finished assignment, a course counts it only if the job gave
  that skill at 85% or better ("Landscaping Fundamentals: 1 of 3 assignments"); the third finishes
  it ("Course complete: you're trained in Landscaping"). Other jobs are done and paid as usual.
- The desk sheet (CareerController): forest green, gold and cream like the Community Board; your
  course with "Drop this course"; each skill's course with its state (ready, in progress, trained,
  or what it needs). Closes with X or by walking away. Fits phone screens (sized to the
  screen inside its top bar since 9.5, scrolls).
- The Skills app's Career tab: a Training card with the course in progress, its bar, "Drop this
  course", and the courses finished. Profiles carry the courses and certificates held (shown in
  9.3).
- Studio-only `OpenDesk` dev action ("Training" or "Certification"). Place version 456.
- **One small call I made:** a course needs only the skill at level 3, not player level 10, so a
  player can train before the Skills app opens. The desk shows their progress and every counted
  assignment gets a toast.

Checks: Lune 255 passed (including: only qualifying jobs count, other skills' jobs aren't blocked,
84% doesn't count, finishing is once, a saved course carries over, nothing touches pay, XP, skill XP,
stars or jobs, enrolling needs the desk). Studio: the prompt (pressing E at the desk) opened the
sheet; a course started from its button; real jobs: Landscaping at 80% and an Apartment Cleaning job
didn't count, three Landscaping jobs at 95% counted 1, 2 and finished; the course dropped from the
phone; no new errors.

## 10. Phase 9.3: Certification Office (done)

- The Certification Office desk (prompt "Get certified", E) lists the seven certificates, each
  with its four checks ticked or not (✓/○ with the player's own numbers: "you're level 5", "you
  have 5", "yours: 95%"). "Get certified" appears only when all four are met; the server checks
  them again and the player must be at the desk. Titles: Certified Landscaper, Certified
  Maintenance Technician, Certified Cleaning Professional, Certified Auto Care Technician,
  Certified Animal Care Specialist, Certified Delivery Specialist, Certified Customer Service
  Professional.
- The certificate is permanent (saved with its time, never removed, never rechecked): a later
  drop in quality doesn't take it away (a Lune test).
- **The certificate wall:** the office's six frames show the certified players in this server, one
  frame each, newest certificate first ("CERTIFIED PROFESSIONAL", their display name, the title,
  "+N more" if they hold others). Empty frames read "Certificate of Professional Standing". It
  updates when someone is certified, joins or leaves. Display names only (already public in the
  server); no new DataStores.
- **Achievements:** "Certified" (first certificate, Gold) and "Certified in Everything" (all seven,
  Elite). 15 achievements in all. Recognition only.
- **Profiles:** "Certified" and "Trained" rows in the Career section, by skill.
- **The Skills app:** a Certificates card in the Career tab (or how to get one), and each skill's
  card in My Skills shows its certificate, course or course in progress.

Checks: Lune 256 passed (requirements one by one: level 5, the course, at least 5 rated, the 90%
average with 89.8% refused and exactly 90% accepted, up to the last 20; issued once; the wall's
order and limit; the achievements). Studio: a full run with real jobs: Landscaping level 5, the
course over three jobs at 95%, two more jobs, then the desk showed all four checks met; "Get
certified" issued Certified Landscaper with the toast and the Certified achievement; the desk
then showed it as certified; the wall's top-left frame showed the player; the profile carried
the certificate, the course and the skill levels; no new errors. Place version 458.

## 11. Phase 9.4: career guidance and the reusable architecture (done)

**Career guidance** (`Util/Qualifications.nextSteps`, pure and tested; sent with the Skills view):
- **Interests** are the skills the player has actually worked in, most finished jobs first.
  Customer Service grows with every job, so it isn't counted as an interest unless it's the only
  one.
- **Next steps** (up to four), one per worked skill, from the real record: the course in progress;
  "Ready to be certified"; what's missing for a certificate, in order (XP to level 5, rated jobs
  still needed, "your recent average is 87%; 90% needed"); "You can start ... at the Training
  Center"; or "N XP to level 3, then its course opens". Certified skills say so.
- **The last place always suggests a skill not tried yet** ("Not tried yet. Jobs like Fence
  Painting build it."), so the guidance widens choices instead of narrowing them.
- **Never restricting:** it only reads the save. Every job stays open, several professions can be
  followed at once, and a change of direction keeps every level, course and certificate (a Lune
  test changes direction and checks the old certificate is still there).
- The Skills app's Career tab, top to bottom: your career so far; **Your next steps** (the
  interests line, the steps, the "suggestions only" note); Training; Certificates; **Later in your
  career** (advanced training, specialized certifications, business registration and commercial
  work are planned; everything earned here carries over). Westbridge isn't named to players yet.

**The reusable architecture.** How a later district (Westbridge) extends Milestone 9 without copying
it:

| To add | Change | Nothing else changes |
|---|---|---|
| Skill levels 11+ | Append thresholds to `SkillLevels.EXTENSIONS` | Saves, the Skills app, profiles and level-up toasts read levels the same way |
| A new career center | An entry in `Config/CareerCenters` (status "Open", its desks, its `place`) and ServicePoint parts in the world with that PlaceId and Service | CareerService finds every open center's desks and puts prompts on them |
| Advanced courses | Entries in `Config/Qualifications.COURSES` with `tier = "Advanced"`, `center = "WestbridgeEnterpriseCenter"` and a higher `skillLevel` | Enrolling, counting jobs, finishing and the desk sheet are the same code |
| Specialized certifications | Entries in `CERTIFICATIONS` naming their course, level, rated count and average | Checks, issuing, the wall, profiles and the achievement count are the same code |
| Requirements on later content | `Qualifications.meets(data, { skill, skillLevel, trained, certified })` | One check for jobs, contracts or business categories |

The Westbridge Enterprise Center is in `Config/CareerCenters` as "Planned" with its future services
(advanced training, specialized certification, business registration, licensing, employee
recruitment, commercial contracts) and no desks. Nothing of it is built or shown in the world.

Checks: Lune 257 passed. Studio: after real jobs (two Gardening, one Dog Walking) the guidance read
"leans to Landscaping and Animal Care" with Landscaping's course open, Animal Care and Customer
Service growing toward level 3, and Property Maintenance to try; the Career tab drew every card;
no new errors.

## 12. Testing (whole milestone)

- Lune: thresholds and levels; course progress (only qualifying jobs at the required quality count,
  once per job, never abandoned or partial ones); certification requirements; next steps; nothing
  changes pay or XP (source checks).
- Studio: each desk, a full course and certification, the Skills app and profile, two players
  training at once.
- Published game: levels, courses and certificates kept after rejoining (added to the guide).

## 13. Not in Milestone 9

Westbridge and Levels 11+, business ownership, employees, financing, contracts (the City Contracts
desk), cars and vans, fuel, maintenance, insurance, fleets, Robux, certified-only assignments, and
any change to pay, XP, skill XP, reputation or job availability.
