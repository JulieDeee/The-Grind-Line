# Milestone 9 plan: professional skills and career foundation (proposal, 2026-12-13)

**State: proposed, waiting for your approval. Nothing here is built.** Numbers marked
**(decision)** need your call. Pay, XP, skill XP and reputation stay exactly as they are unless
you approve a change listed in section 7.

Roadmap: [MASTER_DEVELOPMENT_ROADMAP.md](../world/MASTER_DEVELOPMENT_ROADMAP.md), section 8
("Professional skills and careers") and section 11 (Milestone 9). Today's skills:
[PROFESSIONAL_SKILLS_REVIEW.md](PROFESSIONAL_SKILLS_REVIEW.md).

## 1. The aim

Give Maplewood's seven professional skills somewhere to go before Westbridge: formal skill levels,
training, certifications and career guidance, built as reusable systems that Westbridge's
advanced work and the later business system can require. It stays in Maplewood and within
Levels 1 to 10.

What already exists and is reused:
- **Skill XP**: seven tracks (Landscaping, Property Maintenance, Cleaning, Automotive Care, Animal
  Care, Logistics, Customer Service), quality multipliers, and quality records per skill
  (`SkillStats`, the rolling average of the last 20 jobs).
- **The Skills app** (Level 10): Overview, My Skills, and a Career tab that today says
  "Coming later".
- **The Community Center**, built for this: the **Training Center** classroom (north wing, the
  `CareerTraining` desk), the **Certification Office** (south wing, the `Certifications` desk),
  the **Career Opportunities** job board in the lobby. The City Contracts desk is left for later.
- Milestone 8's profiles, achievements and Community Board.

## 2. Skill levels

- Each skill gets **levels 1 to 10**, worked out from its skill XP (nothing new is saved, and no
  existing player loses anything). **(decision)** Proposed thresholds, the same for every skill:

| Level | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Skill XP | 0 | 200 | 500 | 1,000 | 1,750 | 2,750 | 4,000 | 5,500 | 7,500 | 10,000 |

  At today's rates (about 20 to 160 skill XP a job), level 5 in a main skill takes roughly 25 to
  40 jobs and level 10 well over 100, so it keeps going into Westbridge. To be checked against real
  pacing in Milestone 10.
- **Shown** in the Skills app (each card gets "Level 4 · 620 XP to level 5"), on the public
  profile's top skills, and as a small toast when a skill levels up.
- **Recognition only (decision):** a skill level gives no pay, XP or speed. It's what training,
  certifications and later work ask for.
- **Achievements:** "Skilled" (any skill at level 5) and "Expert" (any skill at level 10), Bronze
  and Gold.

## 3. Training (the Training Center)

- At the instructor's desk a player picks a **course** for a skill once that skill is at **level 3
  (decision)**. One course at a time.
- A course is **supervised practice, not a quiz**: finish the next **3 jobs** that use that skill
  at **85% quality or better (decision)**. Lower-quality jobs simply don't count; nothing is lost.
  It reuses real work instead of adding a mini-game.
- Finishing gives **"Trained: Landscaping"** (and so on), kept for good, shown in the Skills app
  and on the profile.
- **Course fee (decision):** none, or a small fee ($50 to $150) as Maplewood's first money sink
  for skills. I recommend **none** until the Milestone 10 economy review.
- A course can be dropped at any time at no cost.

## 4. Certifications (the Certification Office)

- At the testing desk a player can be **certified** in a skill when they have:
  1. that skill at **level 5 (decision)**;
  2. the course for it finished;
  3. an average quality of **90% or more (decision)** over their last 20 jobs in it (already
     recorded).
- Every check is on the server; nothing to type. The certificate is issued at once, kept for
  good, never expires and can't be lost **(decision)**.
- Shown in the Skills app's Career tab, on the public profile (a "Certified" badge per skill),
  with a framed certificate added to the Certification Office's wall of names. "Certified in all
  seven" gives a Gold achievement.
- **Multiple qualifications:** a player can hold any number, and switch between them freely.
- **Built to be required later:** one `Config/Qualifications` list (trained and certified, per
  skill) that a Westbridge job or a future business category can name as a requirement, with one
  `Qualifications.meets(data, requirement)` check. No business is built here.

## 5. Career guidance (the Skills app's Career tab)

- **Next steps**, worked out from the player's own history by a pure, tested function. For
  example: "Landscaping: 120 XP to level 4", "Animal Care: you can start the course", "Cleaning:
  your average is 88%; 90% needed for certification".
- **Never restricting:** suggestions only. Every job stays open as today.
- The "Coming later" rows become real: skill levels, training, certifications, and (if section 7
  is approved) advanced assignments.

## 6. Scripts and data

| New | Purpose |
|---|---|
| `Shared/Util/SkillLevels` | Pure: the thresholds, a skill's level and progress. |
| `Shared/Config/Qualifications` and `Shared/Util/Qualifications` | Pure: the courses and certifications, their requirements, `meets`, and career next steps. |
| `Server/Services/CareerService` | Courses (enrol, count qualifying jobs through `JobService.onCompleted`, finish), certification checks, the desks' prompts. |

| Changed | Change |
|---|---|
| SkillsApp | Levels on the cards; the Career tab. |
| PublicProfile and PeopleApp | Skill levels, "Trained" and "Certified" on profiles. |
| Config/Achievements | Skilled, Expert, a first certificate, all seven. |
| Community Center (Studio) | The desks get ProximityPrompts; the certificate wall in the Certification Office. |
| Template | `Training = { Skill = "", Jobs = 0 }`, `Trained = {}`, `Certified = {}` (through Reconcile). |

Server-authoritative throughout; nothing typed by players; no new DataStores.

## 7. Advanced assignments (optional, needs your approval)

The roadmap lists "advanced assignments". Two choices:
- **A. Defer to Westbridge (recommended).** Westbridge's commercial work is where premium jobs
  belong. Milestone 9 stays recognition and qualifications only, with **no pay change**.
- **B. A small start in Maplewood.** The Career Opportunities board posts a few certified-only
  versions of existing jobs at existing sites (for example a full-property grounds contract for a
  Landscaping-certified player), paying **25% more (decision)**. This changes pay, so it needs
  your approval and would be rechecked in Milestone 10.

## 8. Phases

| Phase | What | Size |
|---|---|---|
| 9.1 | Skill levels, the Skills app cards, level-up toast, profile levels, Career tab next steps | about 1 session |
| 9.2 | Training Center courses | about 1 session |
| 9.3 | Certification Office, certificates on profiles and the wall, achievements | about 1 session |
| 9.4 | (Only with option B) advanced assignments on the Career Opportunities board | about 1 session |
| 9.5 | Testing (Lune, Studio with one and two players) and closeout | about 0.5 session |

Each phase ends with the usual routine: automated and Studio tests, save, docs, commit, push and a
report.

## 9. Testing

- Lune: thresholds and levels; course progress (only qualifying jobs at the required quality count,
  once per job, never abandoned or partial ones); certification requirements; next steps; nothing
  changes pay or XP (a source check, as in 8.3).
- Studio: each desk, a full course and certification, the Skills app and profile, two players
  training at once.
- Published game: qualifications kept after rejoining (added to the guide).

## 10. Decisions for you

1. Skill level thresholds (section 2), and recognition only.
2. Course: unlocked at skill level 3; 3 jobs at 85% or better; **no fee** (recommended) or a
   small fee.
3. Certification: skill level 5, the course, 90% average over the last 20 jobs; never expires.
4. Advanced assignments: **A, defer to Westbridge** (recommended) or B with a 25% premium.

## 11. Not in Milestone 9

Westbridge and Levels 11+, business ownership, employees, contracts (the City Contracts desk),
vehicles beyond the bicycle, Robux, and any change to pay, XP, skill XP or reputation not listed
above.
