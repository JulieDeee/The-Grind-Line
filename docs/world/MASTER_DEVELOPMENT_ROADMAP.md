# The Grind Line: master development roadmap (to the Level 30 public launch)

Added 2026-12-12, from your Phase 7.5 approval and strategic update. This is the long view across
districts. Maplewood's own milestones stay in [MAPLEWOOD_ROADMAP.md](MAPLEWOOD_ROADMAP.md); the
current milestone is in [MILESTONE_7_PLAN.md](../gameplay/MILESTONE_7_PLAN.md).

**Start with nothing. Answer the call. Build your empire.**

Every item below carries one of these labels:

| Label | Meaning |
|---|---|
| **Confirmed** | Your decision. Not up for change without you. |
| **Built** | Approved, built and in the game today. |
| **Proposed** | A planned direction or target, not final. Exact numbers and levels are settled in that area's own plan. |
| **Documentation only** | Written down for the future. Nothing is built, and nothing in the game presents it. |
| **Needs approval** | A decision still open. Nothing is built until you decide. |

## 0. How we work now, and the work list (Julie, 2026-12-19)

### Julie's consolidated response, 2026-12-19 (late): decisions (Confirmed)

"No publication is authorized by this message."

**The Level 11 expansion:** "I am very pleased with the additional job opportunities identified across Westbridge."
- **One inventory:** Gameplay consolidates Commerce Park, Motor Row, the municipal properties and the CDL Academy, without double-counting. It distinguishes:
  - unique mechanics;
  - individual assignments;
  - confirmed locations;
  - assignments needing Studio verification;
  - assignments waiting for vehicle safety.
- **Big properties** are split into manageable jobs. Her example: Economy Motors' 13 display cars are washed over several smaller jobs, not one.
- **Mechanics:** existing ones are reused wherever possible.

**Vehicle safety:** develop the rule.
- It accounts for today's vehicles and for future commercial vans and trucks, without a redesign when commercial driving arrives.
- Held jobs are released once their areas are verified safe.

**Transportation:**
- Test obstacles stay as they are.
- The bike's "returned to the Garage" message is **approved**.
- Complete the protected driving-label integration and QA's driving regression tests.
- T&L says when Julie can start the 2-player Studio test.

**The player-data repair:** the separate technical approach is **approved**.
- The driving and player-data fixes stay publishable apart from Levels 11 and 12.
- **Because Robux purchases are affected, QA verifies:**
  - successful purchase acknowledgement;
  - receipt retry handling;
  - no duplicate rewards;
  - no lost purchases;
  - ownership persistence after rejoining;
  - recovery if a player disconnects during a transaction;
  - full-save job completion and settings changes.
- **Measured data use:** the server and client figures are confirmed after all departments' changes.
- **New replicated player data** must be reviewed by Gameplay before it's introduced. This is a standing requirement.
- "Do not simply move excessive data elsewhere without considering replication and performance."

**Fashion:**
- **Continue:** the avatar investigation and the three repairs.
- **Players keep their own Roblox appearance** wherever reasonably supported.
- **Players' own layered clothing:** never removed automatically without an appropriate wardrobe design and her approval.
- **Verify:** the clothing and accessories actually visible, not just the Wearing indicator.
- **Avatar Settings:** Julie checks them herself.

**Customer portraits:**
- **The list:** one list of the five Motor Row managers and the academy's customer, with names, roles, ages, personalities and looks, for her OpenArt portraits. Drafted in [CUSTOMER_PORTRAIT_REGISTER.md](../gameplay/CUSTOMER_PORTRAIT_REGISTER.md).
- **Until the portraits come:** Contacts use initials.

**Later the same night (Confirmed):**
- **The customers:** Julie approved all seven customer profiles, including **Ms. Tran** as Westbridge's parks supervisor. She's in the expanded Level 11 inventory. That settles A2, A3 and D of the approval request.
- **The portraits:** Julie prepares all seven in the soft-3D style. Contacts use initials until each one is uploaded and verified.
- **The register:** it now keeps the current soft-3D standard (Part 1) apart from the retired photorealistic library (Part 2).
- **Carry on:** with approved work, without waiting for her remaining decisions. "No publication is authorized at this time."
- **Reporting:** she confirmed this reporting and coordination approach going forward.

**One approval request** ([APPROVAL_REQUEST_2026-12-19.md](APPROVAL_REQUEST_2026-12-19.md), sent with its pictures) for:
- the four customer questions;
- the detached house at 32 × 26 with the corrected lots;
- Interior Design's four glass-front decisions, with images.

**Coordination:**
- **Studio:** departments watch Studio availability and claim it themselves.
- **Safeguards:** keep coordinated access, save protection and the publication safeguards.
- **Reporting:** only completed work, real blockers and decisions. No repeated reminders or scheduling discussions.

### Julie's directive, 2026-12-19 (evening): the current decisions (Confirmed)

Julie confirmed these after reviewing the daily briefing, this roadmap, the residential plan, the
interior standard, the home catalog and the Level 11 job inventory. **Where anything else in this
roadmap disagrees, this list wins.**

**Direction**
- **The goal:** a polished, fully playable Levels 1–30 private alpha, then the public launch when the
  game is ready. Work is completion-based. Nothing approved is cut for a date.
- **Gameplay progression is the immediate priority:** the world is largely built and now has to be
  playable. World, Residential, T&L, Interior Design and UI/UX carry on alongside.
- **Integration:** as departments finish, their work goes into Studio, is checked and saved at safe
  checkpoints, then published to Grind Line Test. Executive Development tells Julie when a build is
  ready to publish.

**Level 11 (Westbridge) and Level 12 (commercial services)**
- **Level 11 is Maplewood's mechanics at a larger scale, for higher pay.**
  - The jobs:
    - sweeping;
    - lawn mowing;
    - residential and commercial cleaning;
    - pressure washing;
    - leaf blowing;
    - dog walking and group dog walking;
    - deliveries;
    - window cleaning;
    - fence painting;
    - vehicle washing;
    - gardening and grounds maintenance.
  - Existing systems, equipment and mechanics are reused.
  - It's not a delivery simulator: offers are balanced across the categories.
- **Level 12 gets the specialised commercial jobs:** the commercial supplier, warehouse, catering,
  event and business delivery jobs.
  - Working systems keep working; only their level requirements change.
  - **Gameplay reconciles the inventory:** it lists 15 jobs, the branch has 16. Gameplay is sending
    the current list with each job's level.
- **Kept in the roadmap, order and unlocks to be reviewed with their plans:**
  - sorting;
  - order picking;
  - packing;
  - barcode scanning;
  - restocking;
  - quality inspection;
  - machine operation;
  - food preparation;
  - equipment handling.

**Progression rules (permanent)**
- **Levels 1–10 stay easy and rewarding.** From Level 11, progression is more substantial.
- **XP:** Level 11 to 12 needs **3,000 XP** (was 1,800).
- **Removed completely:** the travel allowance, and the new-customer bonus ($50 and 25 XP).
- **Pay:** fixed payments per job, balanced on the work, its difficulty and typical travel time.
  Delivery driving is part of the job's pay. The quality tips stay.
- **XP and cash are set independently.** XP is never worked out as a percentage of pay.
- **Final numbers:** pay, XP and progression times are measured in playtests before the final
  balance.
- **Rolling six-level eligibility:** offers come only from the player's level and the five below it.
  - For example: Level 5 gets 1–5, 11 gets 6–11, 20 gets 15–20, 60 gets 55–60.
  - It's configurable and applies automatically as levels are added.
  - Every window is checked for job variety, customers and multiplayer capacity.
- **Gameplay assesses, without delaying the core work:**
  - active assignments when a player levels up;
  - older customer relationships;
  - weighting toward newly unlocked jobs.

**Player data**
- **Order:** the Studio save copy is finished and verified before any version-6 code. Until Julie
  approves the publication, the version-6 code runs only in Studio.
- **Before any build with the new save format is published, it's demonstrated that:**
  - existing saves migrate successfully;
  - the original is protected if a migration fails;
  - cash, XP, reputation, skills, inventory, equipment, vehicles, clothing and property are kept;
  - no reward or possession is duplicated;
  - repeated joins and server shutdowns are safe;
  - a recovery procedure is documented and tested;
  - rollback safeguards are in place.
- **Also stated:**
  - banked XP stays;
  - the tester shortcut never overwrites real progress;
  - **no new-format publication without Julie's explicit approval.**
- **Before Julie's playtest:** once Level 11 is in, Gameplay tests the whole progression and jobs,
  fixes what it finds and finalises the economy.

**Names** (internal ids and saved keys stay where changing them is risky)
- **Cedarbrook:** Brookhaven is renamed.
- **Harvest Foods:** Keystone Foods is renamed (internally `Keystone`).
- **Wallet:** the Bank app is renamed (internally `Bank`).

Signs, branding, phone screens, introductions, Maps, configuration, plans and marketing are all
updated.

**Westbridge homes**
- **The plan is approved:** 16 townhomes, 10 apartments in two buildings and 9 detached houses, 35
  in all. The layouts, architecture, addresses, landscaping and World's four street adjustments stay
  approved.
- **Townhomes:** they grow to **19 × 32 to restore the en-suite**, subject to the measured prototype.
- **Apartments:** stairs only, with no working lifts. They're finished properly, not left as
  greyboxes.
- **The detached house gets a refined floor plan:**
  - a double bed with comfortable room in the main bedroom;
  - a sofa, TV and coffee table in the living room;
  - dining, preferably for four;
  - a dedicated fridge place;
  - **a functional dressing room**;
  - the study, den, driveway and private garden kept.
- **Prototypes first:** one of each type is built and measured before copies. If performance is a
  problem, the prototypes and shared assets are optimised first.
- **Owned homes keep their address, GPS directions, furniture, decorations and ownership across
  servers.** Several players may own the same address, with no limit on how many homes are
  available.
- **Still under review:** prices, unlock levels, buying, renting and moving, with the housing
  economy and ownership plan.

**Interior Design: all seven decisions approved**
1. **Interiors stay private** to their owners and authorised guests. **Homes with floor-to-ceiling
   windows show the owner's real interior** to people looking in: their furniture, decorations,
   finishes and Design Kits, never a generic stand-in.
2. **Furniture:** each piece placed is bought separately, and stays owned and reusable.
3. **Walls and floors:** Roblox's own materials, in custom colours.
4. **Single beds:** one added to each of the three collections.
5. **Paint and flooring:** bought with in-game cash, room by room.
6. **The standard package:** standard walls and floors, a kitchen, a bathroom, laundry, lights and
   blinds. Furniture moves with the player.
7. **Design Kits:**
   - preview before buying;
   - switch between owned compatible kits for free;
   - restore your own interior;
   - several kits per compatible floor plan.

**Requested:** a technical proposal on whose interior shows through a glass-front home when
several players own the address, with distance-based loading and optimised assets.

**Still under review:** more collections, the catalog expansion, premium designs and their prices.
The three collections and their prices are unchanged.

**Transportation & Logistics**
- **Sedan A and SUV B are the approved designs.** Their final visual and performance results come
  to Julie before they replace any displayed vehicle.
- **localhost:34999:** the MCP permission is already configured. If the asset helper still fails, T&L
  finds the real cause and reports what needs correcting. Julie isn't asked to configure it again.
- **Kept:**
  - interchangeable wheels;
  - paint masks;
  - future premium finishes;
  - matching parked and drivable models;
  - the performance targets;
  - the commercial library;
  - the forklift and pallet jack;
  - the academy;
  - Class B and Class A;
  - fuel and fleet storage;
  - transport careers.
- **Reviewed at their milestones:** buying, prices, running costs, unlocks and courses.
- **The referral scooter** stays in the backlog.

**World**
- **The Enterprise Center** goes to Julie for visual review when ready.
- **Commitments kept:**
  - three Maple Creek Trail bridges;
  - the trail's connections and the link to the Commons;
  - natural edge buffers;
  - Downtown;
  - the Business District;
  - Cedarbrook's blueprint and roads;
  - the trail's extension into Cedarbrook.
- **The possible farmland near Hartwell Hardware and at the end of Westbridge is preserved.**
  Nothing else is built there.
- **Visual quality, environmental shadows and landscaping stay.** Performance problems are
  investigated before any visual cut is proposed.

**Fashion, QA and performance**
- **Julie's phone tests on version 87:**
  - Part R and R12;
  - rejoining and reset;
  - the Wardrobe's states;
  - the bike;
  - the Westbridge corrections;
  - L1, L2 and the joining logs.
- **Clothing rules:** clothing shows as equipped only when it's visible, and players can't buy
  clothing they can't wear.
- **On hold until the clothing system is verified:** the blazer trial and the catalog expansion.
  Modern-avatar compatibility and 3D layered clothing come to Julie separately once Part R passes.
- **Attributes:** the attribute issue isn't resolved by the clothing fix. Departments carry on, and
  the remaining warnings are verified.
- **Performance:**
  - the repeat-route memory and frame-time baseline is completed;
  - the mobile, multiplayer, persistence, security, commercial driving and warehouse clearance
    checks stay open;
  - **reliable phone measurements come before large numbers of new homes are copied.**

**UI/UX & Phone**
- The premium redesign continues, with the Wallet name.
- With Gameplay, the travel allowance and bonus come out of call cards, Messages and earnings.
- The phone reflects the new Level 11–12 progression, the eligibility rule, introductions and future
  home and vehicle unlocks.
- Ringtones, premium wallpapers and future customisation stay in the roadmap.

**Portraits and creative assets**
- **Maplewood's existing customer and resident portraits are approved for continued use** and
  aren't replaced.
- **Excluded:** any asset that was moderated or isn't cleared stays out.
- **The 11 new Westbridge portraits** are assigned and checked in the game, matching the revised
  Level 11–12 inventory and the Harvest Foods name.
- **Tracked, including work done outside Claude's sessions:**
  - new portraits;
  - premium phone icons;
  - wallpapers;
  - seasonal assets;
  - interior concepts;
  - marketing art.

**Business & Economy (Department 05)**
- **Business ownership is a Level 30 launch requirement:** one reusable framework for every
  profession.
- **Status and proposed design:** [BUSINESS_FRAMEWORK_PLAN.md](../business/BUSINESS_FRAMEWORK_PLAN.md).
  It covers:
  - registration and licensing;
  - startup costs and finances;
  - contracts and recurring contracts;
  - employees and wages;
  - equipment and vehicles;
  - managers;
  - several locations.
- **Not yet approved:** details, costs, automation and unlocks.

**Marketing and launch**
- The monetization and store-page proposals continue, with no unapproved Robux products or prices.
- **Careers never need Robux.** Premium purchases are mainly lifestyle, personalisation and cosmetic.
- **The launch requirements stay:**
  - audience eligibility;
  - ratings;
  - data deletion;
  - purchase verification;
  - referral eligibility.

  Roblox's current rules are checked before each launch action.
- **No public launch is authorised.**

**How progress is reported:** approved work → in development → done outside Studio → in Studio →
tested → saved (version) → published to Grind Line Test → complete and verified.

**Superseded on 2026-12-19 (kept below only as history):**
- the travel allowance;
- the new-customer bonus;
- the earlier Level 11 job structure, with the commercial jobs at Level 11;
- 1,800 XP from Level 11 to 12;
- the names Brookhaven, Keystone Foods and Bank;
- redoing Maplewood's portraits;
- Residential's recommendations to keep the townhomes 19 × 30 and merge the dressing room.

### The direction (Confirmed)

- **Milestones are reached by finishing, not by date.**
  - January 8 is no longer a hard deadline. The launch can move a week or more for a better game.
  - No gameplay feature is cut to meet a date.
- **Approved work starts as soon as its resources and dependencies allow.**
  - Departments work in parallel wherever it's safe.
  - Nothing waits for a scheduled approval date when Julie is available to decide now.
- **Fewer messages:** no repeated status reports. Julie hears about finished work, genuine blockers
  and important decisions.
- **This roadmap tracks completed work and remaining tasks.** The dated schedules in section 13 are
  history.
- **These stay:** coordinated Studio access, testing, save protection and version control.
- **The level loop:** build a level until it works → Gameplay tests it → Julie plays it → fix what
  she finds → finalise its economy → the next level. Level 11 first, then on through Level 30.
- **The scooter** stays in the backlog until core gameplay has progressed enough.

### Level 11 (Confirmed 2026-12-19; approved to start immediately)

- **The jobs:** all 15 jobs in [LEVEL_11_JOB_INVENTORY.md](../gameplay/LEVEL_11_JOB_INVENTORY.md)
  are approved. Earnings and XP stay provisional until playtesting.
  **Revised the same evening:** Level 11 keeps Maplewood's kinds of work at a larger scale, and the
  specialised commercial jobs move to Level 12 (the directive above). Gameplay is reconciling the
  list.
  - The warehouse sweep, pressure washing and exterior detailing must not be dropped.
- **More service jobs:** Westbridge must not feel like a delivery simulator. Gameplay adds commercial
  service jobs wherever existing mechanics, equipment and workstations can be reused, assessing:
  - Sawyer Lumber yard organization;
  - Precision Auto Spa interior cleaning;
  - Commercial Motors showroom cleaning;
  - Premier Automotive window cleaning;
  - Economy Motors vehicle washing;
  - the Commercial Driving Academy's grounds;
  - Lakeside Event Rentals event tear-down;
  - commercial lawn mowing and grounds maintenance;
  - fence painting where it fits.
  No new systems where existing ones do the job.
- **Job mix:** the incoming-call selection must stop deliveries dominating the general pool. It gives
  a balance of maintenance, cleaning, automotive, logistics and business work. Preferred work stays
  for players who choose logistics or another category.
- **Economy, all subject to playtesting** (revised the same evening: see the directive above):
  - fixed payments per job, with delivery driving part of the pay (the $125-a-minute rate is only a
    starting point);
  - the existing quality-based tips;
  - Standard equipment compatibility and the existing Professional equipment benefits;
  - 3,000 XP from Level 11 to 12.
  - ~~travel allowances from Maplewood~~ and ~~the one-time $50 and 25 XP new-customer bonus~~:
    **removed completely** (Julie, 2026-12-19 evening).
  - No reward may be farmable by accepting and abandoning jobs.
- **Customers:** the names and roles are approved; names may change to match a portrait. The
  introduction system is approved, and missed or declined calls never stop a player meeting a new
  customer for good.
- **Mr. Collins's welcome message**, word for word: "Congratulations! You've built a great
  reputation here in Maplewood. Businesses across Westbridge are looking for reliable people like
  you, and I've been putting in a good word. Keep an eye on your phone — new opportunities are
  coming your way."
- **Before public launch:** the one-active-assignment-per-customer limit is reviewed. With 36 players
  a server, several independent assignments can run at one business wherever practical, without
  players interfering with each other.
- **Save protection:** Studio's own save copy is approved, subject to verification. The migration,
  backup and recovery safeguards stay. **The new save format is not published until it's verified
  and Julie approves the publication.**
- **Portraits (final, 2026-12-19 evening):**
  - **Maplewood's existing customer and resident portraits are approved** and stay. Nothing
    replaces them.
  - **Julie made the 11 Level 11 portraits,** and they were uploaded on 2026-12-19 with no errors.
    The ids are in [CUSTOMER_PORTRAIT_REGISTER.md](../gameplay/CUSTOMER_PORTRAIT_REGISTER.md), and
    Gameplay sets them in `Config/NPCs`.
  - **Stays retired:** the photorealistic library, including the moderated asset.
  - Customers are only ever Mr., Mrs. or Ms. and a surname.

### Westbridge homes (Confirmed 2026-12-19; approved to start immediately)

- **The plan** ([WESTBRIDGE_RESIDENTIAL_PLAN.md](WESTBRIDGE_RESIDENTIAL_PLAN.md); Julie reviewed
  3f2787f, and edd9a37 is the same plan without dates, with World's street answers) is approved:
  - 16 three-storey townhomes, 10 apartments in two buildings and 9 two-storey detached homes: 35
    purchasable residences;
  - the bigger sizes, the site layout, the architecture and the materials;
  - the street adjustments, subject to World's access and clearance checks (World has agreed all
    four).
- **Exteriors:**
  - townhomes vary their brick colours, doors, window boxes and planting;
  - detached homes vary their porches, shutters, doors, roofs and planting, and have usable private
    backyards;
  - the apartment buildings get attractive entrances, proper signs, warm lighting and landscaped
    courtyards;
  - the park stays, with paths to the streets and the trail network.
- **Floor plans** are approved, with these refinements:
  - a laundry closet in each apartment;
  - stairs, doors and halls checked against real Roblox character sizes and phone movement;
  - rooms that fit the existing furniture;
  - working access to balconies and gardens.
- **Who owns what:**
  - **Residential:** exteriors, shells, floor plans, doors, windows, stairs, room boundaries,
    furniture positions, swappable interior surfaces, addresses and entrances.
  - **Interior Design:** furniture collections, kitchen and bathroom finishes, interior lighting,
    floors and walls, accessories, standard interior packages and Premium Home Design Kits.
  - The two agree their technical standards before any interior is built.
- **The swappable-interior architecture is approved.** A Premium Design Kit replaces a whole interior
  without touching the exterior or the floor plan. Homes stay persistent and private: residence,
  address, furniture and customisation carry across servers.
- **Performance first:**
  - build one townhome, one detached home and one apartment building;
  - measure each (parts, triangles, draw calls, memory, lighting, phone performance);
  - optimise the shared pieces before duplicating them.
  - The apartments are finished properly, not left for a deadline.
- **In parallel:** prices, level requirements, buying and ownership, each brought to Julie as a
  proposal when ready.

### Done

- **The daily executive briefing runs automatically** (Julie, 2026-12-19). It's a scheduled task in the
  Claude app, `grind-line-daily-briefing`, every day at 7:35 AM Eastern so it's ready by 8:00.
  - **What it does:** it reads commits, these docs, the shared notes and each department's latest
    report, with no Studio changes, commits or messages.
  - **Where it goes:** each run appears under Scheduled in the sidebar and is saved to
    `briefings/<date>.md`, which isn't committed. The latest copy is `daily-briefing-latest.md` in the
    shared notes.
  - **What it can't cover:** the briefing doesn't replace urgent escalation, which Executive
    Development still does at once.
- **Version 86 published to Grind Line Test** by Julie (2026-12-19). Studio is open again, with a
  priority queue instead of dated slots (`next-coordinated-save.md`).
- **The Studio save copy** is built and tested off Studio (Gameplay, branch `gameplay/level11`).
- **The Level 11 contacts are cast** (names, roles, businesses), and Julie's 11 portraits for them
  are uploaded. The 84-portrait photorealistic library stays retired. Maplewood's own portraits stay
  (Julie, 2026-12-19 evening).
- **The floating bicycle (Q-T6) is fixed and tested in Studio** (T&L, a3cc09c):
  - the bike parks only on ground near the rider's feet, never on a vehicle;
  - there's no Ride or Retrieve while seated;
  - with no ground nearby, it goes back to the Garage;
  - 20 on/off cycles leave nothing behind.
  The phone check comes at the next publication.
- **The planning labels (Q-T10) are hidden in play** (World, 4a76e55). The 30 floating labels over
  Westbridge's greybox, and any added later, stay visible in Studio's edit view only. Nothing was
  deleted, and it's playtested. Hiding the planning films and tidying unbuilt sites (the rest of W15)
  is still to do.
- **The empty flower beds (Q-T8): decided, with Gameplay.** The bare beds are the 16 porch beds at
  Maplewood's 8 homes, and each is the Gardening job's work area. Planting them would block the job,
  so each server starts with the job's own finished flowers in them instead. A Gardening job still
  clears and replants them, with the same pay and work. No uploads are needed.

### Resolved: asset uploads paused (2026-12-19)

**Cleared the same day:** Julie's account is clear, and uploads have resumed for every department.
**Julie's rule (final, 2026-12-19 evening):**
- **Used:** Maplewood's existing portraits, already in the game, and Julie's 11 new Level 11
  portraits.
- **Not used:** the photorealistic library (`customers/Portrait Uploads/` and the 7 uploaded from
  it, including the moderated one).

The record of what happened:

- **What happened:** while uploading the 11 portraits, 7 went through. Then Roblox refused the rest
  with HTTP 403 "User is moderated", so Julie's account picked up a moderation action partway
  through the batch.
- **What's paused:** every department's uploads (images, meshes, audio, generation, imports), until
  Julie checks her account on roblox.com. Studio work with assets already in the place goes on.
- **Possible cause, unconfirmed:** Roblox may treat photorealistic faces as images of real people.
  If so, the photorealistic standard needs a different way into the game.
- **Julie's check (2026-12-19):** Roblox moderated image asset 73119793551848, an AI-generated
  portrait from the library. Julie has asked for a manual review: it's a fictional character, not a
  real person, and contains no personal information. **Uploads stay paused until her account is
  clear.** No more photorealistic portraits are uploaded until the review is decided, because each
  rejection can add to the account's record.
- **What it holds up:** the four remaining Level 11 portraits (Contacts can show initials until
  then), T&L's sedan and SUV, and any department's new meshes or images. Residential's homes, World's
  fixes and Gameplay's code need no uploads.

### Level 11: what's left until Julie can play it

| Task | Who | Waiting on |
|---|---|---|
| Messages (D5) | Gameplay, Dept 12 | **Built and tested** on `gameplay/level11` (300 tests); goes in at Gameplay's Studio turn |
| The Studio save copy in Studio, verified | Gameplay | **Built and tested** on the branch; goes in first. Studio's API access is off (Julie's setting), so no Studio play can touch a real save; it's checked on its in-memory path now (Executive Development's call, 2026-12-19). The copy-from-real-save check comes before any version-6 publication, and Julie decides then how it's run |
| The level cap and banked XP (levels to 12) | Gameplay | **Built and tested** on the branch; after the save copy's check. **Gated to run only in Studio** until Julie approves the version-6 publication, so a Grind Line Test publication in the meantime stays on the current save format. **The gate is in Studio and on main** (5a87a40): `V6_APPROVED = false` in `Config/Levels` and `Data/Migrations`. A test shows a published server stays at Level 10 and save version 5, and 312 tests pass |
| Westbridge's district entry (D1) | World | **Published** (version 87) |
| Calls (D2): the call card | Gameplay, Dept 12 | **Revised 2026-12-19 (evening):** the travel and bonus lines come out (both removed completely); the card shows the fixed pay |
| The reconciled Level 11 and Level 12 job list | Gameplay | Gameplay is sending it (the inventory says 15, the branch has 16) |
| The job sites and markers for Level 11's jobs, then Level 12's | Gameplay | The reconciled list |
| 3,000 XP from Level 11 to 12, and the rolling six-level eligibility | Gameplay, Dept 12 | Confirmed 2026-12-19 (evening) |
| The call balance, the abandon-and-retry guard, missed-call recovery | Gameplay | — |
| Contacts for the Westbridge customers | Gameplay, Dept 12 | The 11 portraits are uploaded (ids in the register); Gameplay sets them at its Studio turn |
| **More Level 11 jobs** (Julie, 2026-12-19): eight assignments aren't enough for Westbridge. Existing mechanics are reused at every suitable property, with many kinds of work per customer, rotating calls, several players per property and bigger jobs at bigger places. Her estimate is 60–85 assignments, not a quota | **Audit:** Gameplay leads. World does Commerce Park, Town Hall, the Commons and others; Executive Development does Motor Row; T&L the academy | The approved 17 go in first; the audit runs alongside, off Studio. The report gives seven counts: mechanics, assignments, businesses and customers, most at once, reused mechanics, properties needing markers, new mechanics<br>**Audits in (2026-12-19):**<br>• Motor Row: 41 possible (MOTOR_ROW_LEVEL11_JOB_AUDIT.md).<br>• World: about 75 new plus six of today's eight, at Commerce Park, Town Hall, the Commons, the Entrance and trail, and the Enterprise Center (LEVEL_11_WORK_AREAS.md, 265e219).<br>• The academy: T&L's, to come.<br>All existing mechanics, so these are ceilings to choose from. Gameplay's inventory brings Julie the choices: new customers, the Enterprise Center's grounds before it opens at Level 14, and the window height limit. |
| **Avatar compatibility** (Julie, 2026-12-19): her real avatar differs from Studio's test character | Fashion leads, with QA's test matrix (standard R15, realistic, slender, blocky, already in layered clothing) | No change to her avatar or the game's avatar settings without approval. Prove a settings change would fix it before recommending one. **Fashion's findings (2026-12-19, from code reading, not yet seen in Studio):**<br>• Studio plays as its own signed-in account, a standard R15 body, so no Studio test ever used her avatar.<br>• The likely cause: her avatar's own layered clothes cover the game's vest, watch and runners, while the Wardrobe still says Wearing.<br>• The fix (once Studio confirms it): set aside whatever of the player's own clothes covers a piece, and say Wearing only when it shows.<br>• Next: Fashion's Studio turn loads her published look onto the test player.<br>• For Julie: read File → Avatar Settings (no change). |
| Gameplay's end-to-end test, then Julie's playtest | Gameplay, Julie | All of the above |

### Approved by Julie, 2026-12-19 ("Approve all", as recommended)

| Decision | Approved | Goes to |
|---|---|---|
| D4: the homes' type and district fields in `Config/Lifestyle` | As proposed | Residential, next Studio turn |
| The Enterprise Center | The name "Westbridge Enterprise Center"; the turning circle at the boulevard's end (56 across, as in the plan since 9825c39; the first-drawn 48 fails the van's clearance); the future hotel's west wall at x 72; registration and licensing at the Center (site 25 keeps the business bank and co-working) | World |
| A tester-only shortcut to start at Level 10 or 11 in Grind Line Test | Yes, never touching real progress; built with Level 11 | Gameplay |
| Movement validation's timing | After the private playtests, before Level 11 goes public | Gameplay (later) |
| Westbridge's four Maps places | As proposed; Cedarbrook hidden until built | World, Dept 12 |
| The Business District | Outer walls now, without waiting for Business Development | World |
| **Later on 2026-12-19:** Level 11 and 12's jobs | The 17-job inventory: Level 11 commercial maintenance, Level 12 logistics and services; Town Hall documents stay at Level 11; the three revised introductions | Gameplay, Dept 12 |
| The six-level job window | Approved **including Maplewood**, on these conditions: unlocked customers stay in Contacts; relationships, stars, skills and job history are kept; an active assignment is never interrupted by a level-up; a fallback when the window has too few jobs; preferred work is kept. Asking old customers for work goes to the backlog | Gameplay, Dept 12 |
| Pay after the travel allowance | **No automatic raise.** Measure first: earnings and XP per hour, travel and waiting time, Standard against Professional equipment, walking against the bike, level progression time, job availability in multiplayer. Westbridge must pay noticeably better than Maplewood. Results and recommendations come after playtesting | Gameplay, QA |
| The Enterprise Center | The concept (limestone podium, glass tower, lantern crown, bronze spire) was already approved: **proceed with construction** | World |
| Harvest Foods | Officially renamed (her directive); consistent on signs, Maps, Contacts, Messages, job cards and config | World, Gameplay, Dept 12; QA checks |
| Harvest Foods' emblem | A, the single ear of wheat | World |

**Interior Design** started its session on 2026-12-19 (`local_2b6cfa43`): first, the swappable-interior
standards agreed with Residential.

### URGENT: the driving test regression (Julie, 2026-12-19)

**Status: fixed in Studio, not yet resolved** (T&L 32f3b1f and 51598f9; QA b07db9d).
- **The real cause:** a Roblox limit. An instance's attributes share 1,024 bytes in all, and a well-used player save already fills the Player's.
  - Version 87's bike fix wrote two new player attributes in the middle of getting in. On a real save the write failed, so getting in stopped halfway: seated, no controls, no way out.
  - A blank Studio save hides it. That's why Julie's existing-player direction found it.
- **A second, older bug** with the same symptoms is also fixed: Get out while reversing held the reverse pedal (51598f9, in the code since M1).
- **Both fixes are in Studio,** waiting for the next save, not published.
- **Fully checked in Studio** (T&L's third turn, 2026-12-19 late; tl-driving-regression-results.md). Every row passed on a full-attribute save, on desktop and the phone emulator:
  - lamps and horn;
  - Gas straight after Get out;
  - curbs and junctions at the limit;
  - getting in from the bike;
  - five in-and-outs by tap;
  - the panel's Reset, Remove and Spawn;
  - tapping the phone while driving.

  The save's figures were unchanged.
- **Left for Julie:**
  - real two-thumb touch on her phone;
  - the 2-player run (she presses Start);
  - rejoining her real save on Grind Line Test.
- **Two small decisions for her** (neither new in version 87):
  - **Obstacles:** the test panel's obstacle is the tester's own parked pickup, so it can be driven. Leave it, or lock obstacles? Executive Development recommends leaving it, since it's testers only.
  - **The bike's message:** getting into the pickup from the bike sends the bike back to the Garage when there's no safe spot by the door, but the "it's back in the Garage" message is dropped. T&L can show it with a one-line fix. Executive Development recommends it.
- **For everyone:**
  - QA's log check L3 looks for "Attribute total payload exceeds 1024 bytes" in every playtest.
  - Gameplay owns the Player's attribute budget, and its InventoryService Equip_ writes are already refused on a full save.
  - **Also live in version 87** (found by Dept 12): PlayerDataService.update rewrites the Player's attributes after every change. On a full Player that can throw, so a job completion or a purchase stops after its data change has already been applied.
    - **The Robux wallpaper receipt:** goes through it. It can't grant twice, but it may never be acknowledged.
    - **The fix:** Gameplay makes those writes unable to throw, first in its next Studio turn.
  - **Gameplay's fix** (499f723 on gameplay/reconcile, 319 tests; not in Studio yet):
    - **What filled the Player:** a full save came to about 1,281 bytes. Two groups nothing read were most of it: `Equip_` (460) and `SkillXP_` (268). They're no longer written.
    - **After it:** the worst case is 553 bytes on the server and 754 on a player's own copy. **Final, after Fashion's deletions (Gameplay, slot 2a):** 444 on the server and 474 on the own copy, so 452 of the 896 are left. A full save measures 17 attributes, about 375 bytes on the server.
    - **No more refused writes stopping anything:** Player writes go through `Util/PlayerAttributes.set`, which can't throw. So a job completion or a purchase can no longer stop midway.
    - **The budget is in code,** with a test that fails on any unlisted name or a worst case over 896 bytes.
    - **The rule** is in [PLAYER_ATTRIBUTE_BUDGET.md](../gameplay/PLAYER_ATTRIBUTE_BUDGET.md) (ff907b9): a new Player attribute needs Gameplay's agreement through Executive Development.
    - **Fashion** moves its notes into a "Threads" Folder. **T&L** may guard `DrivingRole`.
  - **The phone:** writes nothing on the Player.
  - Every department has the rule (Executive Development, 2026-12-19).
- **Julie on version 87 until then:** skip the pickup steps. If she's stuck, Reset Character gets her out.
- **Not yet reproduced:** Gas and Brake missing from the screen entirely. It needs her screenshot, and whether a keyboard or controller was connected.

**Julie's test requirements (later the same day):** the tests reproduce a real player with an existing save and owned vehicles, not only a blank Studio profile, and her data is preserved.
- **They cover:**
  - the bike and the pickup;
  - spawning and retrieval;
  - getting in and out;
  - steering, acceleration, braking and reversing;
  - sudden steering changes;
  - driving while using the phone;
  - owned vehicles and saved equipment;
  - reset and rejoin;
  - multiplayer driving;
  - physical phone controls.
- **How:** with Studio's API access off, each Studio play sets up an existing player through the game's own grant paths. What needs her real save or a real phone is checked on Grind Line Test.
- **Before any publication:** the cause, the fix and the results are reported.
- **Gameplay's changes are ruled out:** none is in version 87, and none touches driving.

In Julie's latest playtest, she couldn't get out of the vehicle, and the gas and brake controls were missing.
- **Who:** T&L and QA investigate jointly, with T&L leading. T&L takes the next Studio turn, ahead of the queue.
- **First suspect** (not a diagnosis): a3cc09c, T&L's bike fix (Q-T6, in version 87), which changed seat occupancy in `VehicleController`, `DrivingService` and `VehicleService`. Gameplay's Studio-only changes since version 87 are checked too.
- **Julie's checks:**
  - getting in and out;
  - the phone's gas, brake and steering;
  - normal driving outside the test;
  - finishing, cancelling and restarting the test;
  - phone and desktop;
  - licence progression and player data.
- **The fix:** restore what worked, with no unnecessary changes to the driving.
- **Not resolved until it's retested in Studio.**

### Top priority: clothing fails on Julie's phone (Part R failed, 2026-12-19)

- **What Julie saw in version 86, on her phone:**
  - tops and pants say "Not for your avatar" (classic clothing can't show on her body);
  - shoes, sunglasses, the Canvas Backpack and the Watch show as equipped in the wardrobe but
    aren't visible on her character.
- **Who:** Fashion & Lifestyle leads and Gameplay supports (equip state on server and client, and
  persistence).
- **What gets investigated:** the whole system, not item by item:
  - body compatibility, and classic versus layered clothing;
  - attachment points;
  - whether equipped items are actually applied;
  - whether Shopping and Wardrobe show the truth;
  - conflicts with players' own Roblox items;
  - rejoining and resetting;
  - a regression from the background loading or the optimized meshes (F07.3).
  - Everything is tested on several avatar body types and compared with the last working version.
- **Julie's rules:**
  - an item counts as equipped only when it's visible on the character;
  - players never buy clothing they can't wear;
  - no catalog expansion and no layered blazer trial until this is fixed.
- **The main cause is found (Fashion, 2026-12-19).** Roblox now refuses any attribute string longer
  than 50 characters:
  - The Wardrobe writes the worn items' ids on the character before dressing. With three or more
    pieces, that list passes 50, so the write fails and dressing stops.
  - The outfit is still saved and shown as "Wearing", but nothing is put on, including after a
    rejoin or reset. This has been so since version 78.
  - "Not for your avatar" comes from modern (PBR) avatar bodies; Julie's current avatar shows no
    block.
  - **Fashion is fixing all three:**
    - a short code for the outfit, so dressing can never stop;
    - classic tops and pants on PBR bodies;
    - the Wardrobe showing only what's actually on the character.
- **The same limit affects the whole game.** The engine drops longer saved attributes at load, on
  library pieces, vehicles, props and animals. Every department has been told to check its builders and
  code. The Travel Center builder is fixed (7acd4b3). Executive Development scans the whole place at
  its next Studio turn and gives each owner its list.
- **Fixed and verified in Studio (Fashion, 87ef918, 2026-12-19). In Studio, not yet saved or
  published:**
  - **The fix:**
    - the outfit is written as a short code (16 characters for a whole outfit);
    - a piece counts as worn only once it's on the body;
    - Wardrobe and Shopping say "Wearing" only for those, with "Put on again" for a saved piece
      that isn't showing.
  - **Checked on several bodies:**
    - Julie's own avatar: all 8 pieces visible, and back within 7 seconds of a reset;
    - blocky, Rthro and slim bodies;
    - three modern PBR bodies.
  - **Not testable in Studio:** rejoining and two players. Julie's phone re-test covers them (R7).
- **Published to Grind Line Test by Julie (2026-12-19), from version 87.** The Studio hold is lifted.
  Next: Julie re-tests Part R on her phone.
- **Version 87 (2026-12-19):**
  - **Checked before saving:** all 208 game scripts match disk, and a smoke playtest had no script
    errors.
  - **Also in version 87:**
    - the bike fix (Q-T6);
    - D1 and Q-T1, Q-T4, Q-T5 and Q-T10;
    - the Enterprise Center, built and waiting for Julie's review;
    - Sedan A and SUV B in the library (not placed until she approves them);
    - World's and T&L's shortened texts.
  - **Not in it:** no version-6 save code, so players' saves are unaffected.
  - **The re-test:** Part R on her phone, with the new
    check R12 and the log checks L1 and L2. L2 still shows the "Removed invalid attribute" lines
    that are left: Motor Row's, the academy's, the dogs' and a few materials'. Their owners shorten
    them at their next turns.
- **Julie's decision, after Part R passes (not a blocker):** classic 2D tops and pants can't show on
  modern PBR bodies. Fashion tried; they draw scrambled. The shop refuses them honestly before
  purchase. Supporting those bodies needs 3D layered versions, the same technology as the blazer
  trial.
- **The attribute scan is done** (2026-12-19, read-only): 1,083 over-long strings in 136 groups,
  mostly World's Commerce Park and event kit, then Motor Row's, the academy's and the dogs'. Each
  owner has its list (`attribute-scan-2026-12-19.md` in the shared notes). No game code reads them.

### Ready for Julie's decision now

**Decided 2026-12-19 (evening), in Julie's directive above:**
- Interior Design's seven decisions: all approved, with the glass-front homes showing the owner's
  real interior.
- Residential's two:
  - the townhome grows to 19 × 32 to restore its en-suite, subject to the prototype;
  - the detached house keeps a functional dressing room and a double bed in a refined plan (not the
    recommended merge).

**Harvest Foods' emblem** (World, [picture 33](westbridge/33-harvest-foods-emblem.svg), 226e52b).
The rename leaves the old gold keystone on the navy band, so World proposes a wheat mark in the same
gold, in all six places. The letters, colours and lighting stay, and so do the stone keystones over
the office windows (they're architecture).

| Option | What it is | Parts added | Recommendation |
|---|---|---|---|
| **A** | A single ear of wheat, 1.1 × 2.9 | 42 | **A**: clearest at sign distance, cleanest beside the serif letters, lightest |
| **B** | A sheaf of three tied ears, 2.6 × 2.9 (about the keystone's size) | 144 | |

**Julie chose A, the single ear of wheat (2026-12-19).** World builds it at its next Studio turn.
- **Done in Studio, not yet saved (World, 8490eec):** Harvest Foods' 11 sign labels and Premier's reference renamed, with internal ids kept.
- **Still to rename:**
  - Gameplay's texts (Mrs. Becker's lines and place, job pickups, Messages); until then players see both names;
  - the six carton textures, which still print the keystone. World draws replacements with the ear and shows pictures before uploading.

**Julie: the short window jobs and the five short Level 12 deliveries (2026-12-22).** Julie, verbatim: "approve the two short window jobs, and the five short level 12 delivieries for now and what do each one of the five jobs entail?" **Confirmed:** both groups approved, for now. **Read as (Julie told, to correct if not):** (1) both window jobs are offered at their measured times: Mr. Ortiz's Warehouse Front Windows (60 s, $125, 110 XP) and Mr. Hayes's Office Windows (30 s, $65, 70 XP, its reachable panes only; timed again when the courier lane is released); (2) Hartwell Restock, Event Catering Drop, Garment Collection, Fresh Linen Delivery and Kitchen Supply Run get the added work Executive Development recommended and pay for their measured time by the framework. **Still open with Julie:** car-trunk orders (A or B), the site 23 offices as drawn (sheets 36 and 37), and the throw pillows' Robux price (15 a pair proposed, no bundle; Marketing's b57c60a).

**Version 119 saved for Julie's publication (Executive Development, 2026-12-22).** Version 118 (not yet published) plus Level 11's Wave A checkpoint 2 (e539a85: 10 jobs priced by the framework and offered, Mr. Ortiz's and Junction's window jobs pending for Julie) and World's 12ag (50b38ad: Linden Court's lane and sidewalks, ask A's strip, the townhomes' courtyard, the south block resized), both QA-passed. Studio matched main 81458f5 in every script group. Level 11 now offers 32 jobs.

**Julie: the offices on site 23, and windows up to the skyscrapers (2026-12-22).** Julie, verbatim: "yes draw them but as we level up i want to be able to wash all the windows 2 stories to sky scrapers. we try to make it happen". **Confirmed:** World's proposal (world-office-space-proposal.md): site 23 in the Business District as the office cleaning gig's home, three two-storey offices (about 45 x 35, 26 high) round a shared lot of about 50 spaces entered from Market Street and the Loop; World draws the plan and a concept picture before building. Window washing grows with level from the ground floor and two storeys up to Downtown's towers. **Proposed:** Gameplay's window ladder (ladder, lift, hanging platform) with T&L's equipment; World keeps the towers' and campus facades fit for platform washing. **Also decided (Interior Design, d941aaf):** throw pillows sold separately, $30 a pair or for Robux, owned pairs swapped free; Marketing proposes the Robux price for Julie.

**Julie: Level 12 truck stop cleaning (2026-12-22).** Julie, verbatim: "level 12 cleaing the truckstop including the poopy bathroom with toilet paper on the floor". **Confirmed:** a Level 12 cleaning gig for Mr. Dawson at the Travel Center, its restrooms included, with toilet paper on the floor. **Proposed:** Gameplay designs it under the ladder (two tasks at Level 12, e.g. sweep the store and lounge, clean the restrooms) on existing mechanics; Executive Development adds toilets, sinks and the mess props to TravelCenter.luau (the restrooms have stalls but no fixtures). **Decided (Julie, 2026-12-22, verbatim: "dang ok thats fine but it would have been funny"):** grimy toilets and toilet paper only, no poop shown. **Proposed:** rating-safe humour (a cartoon stink cloud that clears when scrubbed, a plunger, an "Out of order" sign), for her review with Gameplay's design.

**Julie: rowing and cycling for Fitness (2026-12-22).** Julie, verbatim: "im going to add rowing and cycling for fitness". **Confirmed:** both join running as Fitness activities. **Proposed, not approved:** a Westbridge Cycling Club on the Commons Loop at :15 (the hour's free quarter, beside the runs at :00 and :30 and the Social at :45), on the player's own bicycle; rowing boats on Commons Lake from the timber deck, a lap round the buoys at any time; both give the same Fitness XP as running, at the runs' rate for the measured time, with no new speed limit. Medals: five each and one for all three sports (prompts 21 to 31 in MEDAL_PROMPTS.md). This takes up the Bicycle Club from the Westbridge backlog. **Approved for planning (2026-12-23):** asked "Plan rowing and cycling the way I've described?", Julie answered "Yes, plan both". Gameplay writes the plan (cycling first, then rowing) with World and T&L, after the Level 11 jobs; it goes to Julie before anything is built.

**Julie: about 60 jobs to choose from at each level (2026-12-23).** Julie, verbatim: "i was thinking 60 is a good number of jobs per level what do you think?", then "Yes, 60 to choose from" to "Should 60 mean the jobs a player can get at each level, not 60 new ones?" **Confirmed:** about 60 is the number of jobs a player can get calls for at any one level, not the number of new jobs a level brings. **Told to Julie with the recommendation, details proposed:** each new level brings about 10 to 15 better versions of existing jobs (her ladder), and the older, simpler versions retire as the player moves up; Level 11 finishes at 55 and isn't padded to 60. **Today (main 31ebd31):** Levels 1 to 10 open 23 jobs in all, Level 11 38, Level 12 15, so a Level 12 player can get 76; with Level 11 finished it would be 93. **Next:** Gameplay proposes which older jobs stop ringing at which level, after Level 11; Julie approves the list before any job retires.

**Julie approved the combined plan for Level 11's short jobs (2026-12-23).** Gameplay measured Level 12's nine, Level 11's ready ten and the ten bicycle deliveries in Studio at 57 to 60 fps. Four of the ready ten passed (Travel Center store windows and corner lawn, Sawyer's sweep, the Spa's windows); sixteen jobs came out under the framework's 70 s (6 to 63 s). Asked "Use the combined plan, with 55 Level 11 jobs instead of 68?", Julie answered "yes use the plan". **Confirmed:** (1) five folds: the corner lawn takes its leaves; the store sweep takes the lounge and the drivers' walk's leaves; the Spa's vacuum bays take the birch bed; the Spa's windows take the detailing bays; the Town Hall portico wash takes Town Hall's windows. (2) The bicycle deliveries become three rounds (Motor Row Parcel Round, West Parcel Round, Town Hall Errands), and Town Hall Documents, approved at $250 for what is a 23 s ride, joins the Errands. (3) Kitchen Ingredients and Fresh Produce Order retire; Level 12's Kitchen Supply and Produce Round have their routes. All of it is measured with the last 14 jobs; final pay follows the framework.

**Julie's pictures for the phone (2026-12-23).** **Confirmed:** 42 pictures may be uploaded ("Yes, upload them"): 16 medals and their grey copies, six Shopping pictures, two event pictures and the two pro tools' textures. The event pictures are Department 12's own, taken in the game ("those work", then "Keep the team's"); the two Julie made stay unused in assets. Julie replaced the six realistic Shopping photos with softer, painted versions, which are the ones uploaded; small copies of the realistic ones are kept in assets/Phone Art/realistic. The other 27 medals are uploaded when their achievements are built.

**Julie: the yellow line, the Auto Spa's corner and the lights (2026-12-24).** Julie, verbatim: "motor row parcel round mr hayes has the solid yellow line, and still any job to hartwell hardware has the solid yellow line. we need to fix the sidwalk and purple line next to the autospa. The look just needs to be completed. exterior detail mr delgado has the solid yellow line. in maplewood park there are way to many lights. can we take a few out. also in the westbridge running meeting spot there are way too many lights and they need to be thinned out as well. also while we are looking at the lights around town can we move the ones that are on the sidewalk but have grass near them into the grass?" **Confirmed (her request):** (1) the guide shows its yellow dots on every job, not the solid line; Transportation & Logistics finds the cause and checks every pickup, drop-off and job site at Levels 1 to 12. The line is the guide's fallback when it finds no walking route; Executive Development reproduced it for Hartwell Hardware and Westbridge Auto Service in Edit, where the shop doors don't yet count as openable, so the cause waits for a Play. (2) The Auto Spa's corner: the sidewalk is carried round the end of Gateway Drive and the last purple planning line there is removed (Executive Development, on disk; not in Studio yet). (3) Street lamps: fewer in Maplewood Park (14 today) and at the Westbridge run's meeting spot (6 on the plaza and 4 more close by), and lamps on a sidewalk with grass beside it move into the grass (World Development; pictures to Julie). Trees, planting, shop lighting and the lighting settings don't change. **World's lamp plan (docs/world/STREET_LAMPS_PLAN.md) is approved by Executive Development:** Maplewood Park from 14 lamps to 8, the meeting spot from 10 to 5, and sidewalk lamps moved into the grass beside them unless every nearby spot is blocked. Day pictures only: the game's clock always stands at mid-afternoon.

**Next work, side by side (Executive Development, 2026-12-31, on a recommendation Julie passed on from the separate chat).** Nothing here is a new approval.
- **Gameplay:** Level 16's approved jobs, on disk and switched off, then 17 to 19. The Academy's and the Copper Spoon's timings come first.
- **Residential, with Gameplay and Department 12:** condo buying for Level 16, from what's on main to ready to open. It needs Julie's yes to the first condo's finished inside; trade-in is still Julie's to decide.
- **World, Interior Design, Transportation & Logistics:** Restaurant Row (site 17), then the bank and pet daycare (site 18), both approved today (`APPROVALS_2026-12-31.md`, items 6, 8 and 9). The business units (site 22), which Level 17 needs, wait for Julie's yes to picture 50.
- **Business & Economy (Department 05):** the Level 17 design, from `docs/business/BUSINESS_FRAMEWORK_PLAN.md`. Its levels and prices are older than Julie's later decisions (a business at 17, the helper at $15,000 cash from 17), so they're worked out again. Julie is asked whether it gets its own session.
- **Transportation & Logistics also:** the Academy's rooms, then rowing's way to the next buoy.

**Julie's answers, late on 2027-01-01 (APPROVALS_2027-01-01, items 14 to 23).** The XP rule after Level 16: 9,000, 10,500, 13,000, 14,000 and 17,000 (Levels 16 to 21), by the hours a level should take and what a player can earn there. Hiring: Ben, Nora and Ruth, swapping free, the hiring words. The helper: the green vest. Pay by the time for Dry Goods Run, Market Restock, the Four-Dog Walk and the Lake Dog Walk. Sites 24 and 25 on the outside only. Mrs. Bennett asks for the south green mowing. Condo A2's inside, with twelve places to decorate: home buying's next turns can go on. Car Care's words and Level 17's server words too. Still hers: opening Level 16, the homes, the companies and the helper, each on its own.

**Version 179 is saved, not published yet (2027-01-02, 03:01; it replaces 178 of 02:46).** In it, on top of 176: oven A in Piazza Kitchen, Buttercup Bakery in the khaki cream with smooth painted boards, and the new pay of four live jobs (Four-Dog Walk $405, Lake Dog Walk $375, Dry Goods Run $345, Market Restock $315). Level 16 passed QA's last pass in Studio (all ten jobs, Dog Visits on foot and by bike, the whole field) and is in it, switched off until Julie says yes. One find was mended the same night: a parked bike no longer hides a dog's button. Ms. Parker's wedding call names the right place now. Two contracts at once (from 19): one visit must finish before the next begins (Executive Development's ruling, which keeps the pace Julie approved; not in Studio). Not tried yet: a real phone. Waiting for Julie: opening Level 16, WB Grill's small light, the bank's blind arches.

**Version 176 is live: Julie published it (2027-01-01, 23:48; the publish took number 177).** It replaces version 174. Restaurant Row can be walked through; Level 16 is in it, switched off. Julie picked oven A for Piazza Kitchen and the warmer color for Buttercup Bakery. Next in Studio: both of them (World), Dog Visits' stopping places (Gameplay), QA's check, then a save, and Julie is asked about opening Level 16. Still to hear from a real phone.

**Version 176 is saved, for Julie to publish (Executive Development, 2027-01-01, 21:05).** Version 174, which is live, plus Restaurant Row and Level 16's eight jobs, which are switched off: 564 scripts, 75,826 parts. New for players: Fountain Coffee, Buttercup Bakery, Piazza Kitchen and WB Grill, inside and out (the pizza oven's place is empty until Julie picks one; their jobs come at Levels 18 and 19); the gold trail out of the Community Center's classroom; taps beside a call's buttons no longer reach the app behind it; each job's pay on its own call in the call list; Mr. Langford's whole sentence on small phones; job names written right on the finished card. QA passed it in Studio; a real phone is still to come. Next in Studio: the oven and the bakery's cream (World), Dog Visits' stopping places (Gameplay), then opening Level 16 once Julie says yes.

**Version 174 is live: Julie published it (2027-01-01, 13:18; the publish took number 175).** It replaces version 172. Home buying's Turn 1 is in it, switched off. Still to hear from a real phone: level-up cards and calls with the new tap pauses. Next in Studio: pictures of the all-clay oven (World, nothing uploaded), three phone fixes (Department 12), then Level 16's first turn, switched off.

**Version 174 is saved, for Julie to publish (Executive Development, 2026-12-31, 19:12).** Version 172, which is live, plus home buying's Turn 1, switched off: 24 changed and 11 new scripts, 559 in all. Nothing is for sale and the studio, Shopping and the wallet work as before. New for players: a tap meant for a call no longer closes a level-up card or a certificate, and a new call takes no taps for half a second. QA passed it with an existing and a new save; a real phone is still to come. Next in Studio: the oven's pictures (World), three phone fixes (Department 12), then Level 16's first turn.

**Version 172 is live: Julie published it (2026-12-31, 17:02; the publish took number 173).** It replaces version 170. Still to hear from a real phone: the Figure Eight with the arrows, the Academy's open rooms, and the garden jobs. Next in Studio: home buying's Turn 1, switched off, with a save of its own.

**Version 172 is saved, for Julie to publish (Executive Development, 2026-12-31, 16:21).** It replaces version 170, which is live. New for players: the yellow spot only on the last two pieces, plants that grow when watered and weeds that go at once; arrows to the next buoy in rowing; the Academy's open rooms, with the trail up its stairs; and the Copper Spoon's dry store with new stock, without its middle shelf, and with nothing to climb. Main cda9d209, 548 scripts, 72,613 parts; Studio was compared with main and the save notes just before. QA passed all of it on Studio's phone view; a real phone is still to come. The helper and home buying are off. Ten new 3D pieces are in it, hidden: nothing uses them yet. After the publish: home buying's Turn 1, switched off, with a save of its own.

**Version 170 is live: Julie published it (2026-12-31, 09:10; the publish took number 171). Level 15 is open, with rowing.** It replaces version 168. The helper is still off. Still to hear from a real phone: the first join at Level 15, Mr. Langford's call, and steering a boat.

**Version 170 is saved, for Julie to publish: Level 15 is open in it, with rowing (Gameplay for Executive Development, 2026-12-31, 04:28).** Julie: "Yes, open it" (`docs/world/APPROVALS_2026-12-31.md`). Version 168 plus two words, `Levels.LEVEL_15` and `Boats.OPEN`; main e68a8368, 547 scripts, 72,521 parts, 840 tests pass. The helper is still off. The Play before the save, on a simulated iPhone, passed: 14 to 15 at 6,500 XP, the card, a boat out and back, the call card's "4 min" and the Community Center's side door. Not seen: a real phone, and a real Level 14 save's first join (the tests cover it). The way back is version 168.

**Version 168 went live on 2026-12-31 at 04:22, by Studio's log (the publish took number 169).** Level 15 is still off in it: the first change for Level 15 went in at 04:23.

**Version 168 is saved, not published (Gameplay for Executive Development, 2026-12-31, 03:12).** Version 166, which is live, plus QA's four small fixes: the Community Center's side door swings out, invisible climb guards at Town Hall, a corner guard at Junction Freight, and the call card's time to the nearest minute. 547 scripts, 72,521 parts, main 6e7fff1c, 840 tests pass. World and Department 12 each played their own fixes in Studio; QA hasn't, and none has been tried on a real phone. Level 15, rowing and the helper are still off. Level 15 gets a save of its own after this one, once Julie gives the word (steps: `docs/gameplay/LEVEL_15_BUILD.md`). For a later round: the certification desk's prompt reaching over the side door, and a level card that can show twice when it's closed while a call rings.

**Level 15 passed QA switched on (2026-12-31).** Played in Studio on version 166 on a computer, an iPad and an iPhone 7 (Studio's simulator), with nothing saved: `docs/gameplay/LEVEL_15_ON_QA.md`. Nothing blocks opening it. Five small findings can wait: three spots on the map (World), the call card rounding a job's time down (Department 12), and a level card that came twice after a testers' tool (Gameplay). QA couldn't row a whole course; Gameplay's own Studio test covers full rows, the hour's two rewards, the first two medals and the 200 points (`docs/gameplay/ROWING_SERVER.md`). Not seen: a real phone, and rowing medals 3 to 5. Level 15 stays closed until Julie gives the word.

**Version 166 is live: Julie published it (2026-12-30, 21:29; the publish took number 167).** It replaces version 163. Next: QA plays with Level 15 switched on inside a Play only; the place itself stays version 166. After that Julie is asked for the word to open Level 15.

**Version 166 is saved, for Julie to publish (Gameplay for Executive Development, 2026-12-30, 20:28).** It replaces version 163, which is live. Version 165 plus the four sweeps at Star Laundry and Brightwater Linen timed again (pay, XP and marks stay) and no dust in Star Laundry's dead ends or between its clean carts. New for players since 163: the six garden jobs and the approved job moves, and the opened floors at Brightwater Linen and Star Laundry. In it but switched off: Level 15, rowing, the helper. 547 scripts, 72,510 parts, main 78a1afe1, 834 tests. QA played version 165 plus the sweeps (docs/gameplay/VERSION_165_AND_TURN_6_QA.md). Not checked: a real phone, Level 15 switched on in this version, and the last cart fix by QA (Gameplay's test driver only).

**Version 165 is a safety save, not for publishing (Gameplay, 2026-12-30, 16:28).** Version 163 plus rowing (off), the job moves with the six gardens (no switch: on once published), the testers' Drive test button, the helper (off), Brightwater Linen's left shelf out and Star Laundry's folding floor open. 547 scripts, 72,510 parts. No 164 was saved; most likely Julie's publish of 163 took that number, as earlier publishes did. Still to come: the four sweeps timed again (Gameplay), QA with Level 15 on, then the save for Julie to publish. With Julie: two pay figures, the helper's look, sites 17, 18 and 22 and their names.

**Version 163 is live: Julie published it and restarted Studio (2026-12-30).** It replaces version 159. After the restart Studio still matches it: 330 of 330 scripts, 72,557 parts. The next save is under way: rowing's server first, then Department 12's rowing pages and medals, the job moves with the six gardens, and the helper. Waiting for Julie's look at the boats on a real phone.

**Version 163 is saved, for Julie to publish (Executive Development, 2026-12-30).** Version 159 plus: Office Windows $190 and 150 XP, Lawns and Dock Apron $375 and 265 XP; the job card with both numbers; Lakeside's fence and path; the Auto Service's cart; the condo's metal finishes in the testers' visit; the lake's buoys; the row boats, for testers only; the gold trail up a porch's steps at Willow Crescent and three Maplewood houses; Apartment Cleaning in 2A finished from the floor (the dresser was out of reach since 2026-12-09); the dust cloth no longer works through a wall; and all of Level 15's jobs with Mr. Langford, switched off, each timed twice with no pay change. 330 of 330 scripts matched main or version 161's own copies (home buying stays out); 72,557 parts; `LEVEL_15` and `Boats.OPEN` false. QA passed it in three parts (`TURN_8_QA.md`, `TURN_8_SECOND_PART_QA.md`, `TURN_8_THIRD_PART_QA.md`). **Known and small:** in 2A a player must dust nearly every spot in reach (44 of 51, the rest behind the desk's chair). **Not checked:** a real phone, a controller, two players on the lake. Version 162 was a safety save. **The save after it:** rowing with its rewards and medals, the helper (both off), the approved job moves and the six garden jobs.

**Version 159 is live: Julie published it (2026-12-29).** The next save is under way: the Auto Service's cart is moved (a safety save, version 161, before a restart of Studio; not for publishing), and the Lakeside fence is next.

**Version 159 is saved, for Julie to publish (Executive Development, 2026-12-28, evening).** Version 158 plus the corner shop's flower stand, now solid. 317 of 317 scripts matched. QA played the repaired window, sweep and litter jobs in both districts, the gold trail on foot, driving and on a dog walk, the phone's counts, bell and buttons on both simulated phones, and the stand (`docs/gameplay/VERSION_158_SECOND_PART_QA.md`). Nothing holds the publish. **Fixed on branches for the next save:** the gold trail that can point through a wall after a jump, and "Finish job" beside "4 of 10" windows, which becomes a percentage. **Not checked:** deliveries' trail, the truck stop restrooms, a real phone. **Next:** the Lakeside fence with its new pay, the Auto Service's cart, the condo's metals and tiles, Mr. Langford's pictures, the row boats for testers, and the timing of Level 15's eight remaining jobs: four single jobs and four whole properties.

**Version 158 is saved, replaced by 159 (Executive Development, 2026-12-28, evening).** It is version 156 plus: the window, sweep and litter repair with the approved pay; the phone pages; Bridge Square's stone planters and black posts; Maple Market Westbridge's warmer walls, notice board and flower stand; Town Hall's shelf boards; the dealers' doors; the silver metals in the testers' condo; and the forklift certificate. 317 of 317 scripts matched. QA's first part passed, with one find: the flower stand can be walked through. Before Julie publishes: World makes the stand solid, QA plays the repaired jobs and the phone's list, and Executive Development saves once more.

**What Level 15 still needs (Executive Development, 2026-12-28, on Julie's question).** **Finished and timed, switched off:** Club Plaza Care, Town Hall Care, the Big Neighborhood Walk, the Fleet Wash Route's six stops, and the mowing at Willow Crescent and Maplewood; Mr. Langford's call and the phone pages (in Studio, unsaved). **Built, to be timed in Studio:** the leaves and windows that fill out the two whole properties, Bandstand Lawns and Community Center Grounds (with the added litter and leaves), Lobby and Front Windows, the Garden Party. **To build:** the apartments and the townhomes as whole properties; Mr. Langford in person (his look comes to Julie first); rowing (planned and answered since 2026-12-24, nothing built; the boat comes first, for Julie to try); the helper (needs its product, which Julie sets up, and a try with several players). **For Julie:** the callers' lines for Level 15 (`docs/gameplay/CALLERS_LINES_LEVELS_15_TO_19.md`), Mr. Langford's look, the boat, the helper's steps. Then QA plays the whole level and it opens with 6,500 XP from 14 to 15.

**Version 156 is live: Julie published it (2026-12-28).** It is what we had been calling 155; publishing 154 used that number. Version 154 plus: a call's long job name and a notice's two lines show whole on phones; Town Hall's file boxes no longer stick out of the back wall; double doors (both Maple Market doors, Economy Motors, Premier Automotive) open together with one button, which was why taps got lost; Town Hall Lawn pays its measured $155 and 115 XP; Level 15's jobs have the approved pay and stay switched off. All 311 scripts matched and QA found nothing that holds it. For the next save: boards under Town Hall's file boxes, and the two dealers' doors both opening outward.

**Julie's answers after the publish (2026-12-28): "yes to all and yes the phone pages look good".** The Cedarbrook plan, the job list, Level 15's pay, Town Hall Lawn's lower pay, stone planters and black posts, the shop's warmer walls with its notice board and flower stand, and Level 15's phone pages: `APPROVALS_2026-12-28.md`. **Version 155:** four small fixes and the new pay. **Version 156:** the phone pages, the square's and the shop's touches, the window, sweep and litter repair. **After it:** the yards' extra work, Mr. Langford's look for Julie, then Level 15 opens.

**Version 154 is live: Julie published it (2026-12-28).** Version 153 plus two fixes for the testers' condo visit: the Look switch no longer covers Quit or the job bar on phones, and A2's balcony door opens. QA passed both on the two simulated phones; an ordinary player sees none of it. It replaced version 145, so the forklift, the Maple Market fix, the park, the new shop and Bridge Square went live with it. Next, for version 155: the call screen fix, Town Hall's records shelf, the three kitchen finishes' pictures, double doors with one prompt.

**Version 153 is saved: version 152 plus Level 15, switched off (2026-12-28).** Players see none of Level 15 yet. All nine of its jobs were played, timed and paid in Studio (`docs/gameplay/LEVEL_15_BUILD.md`), and QA passed today's game with the switch off. **For Julie:** the jobs are quicker than planned, so the pay beside the framework's is Julie's to decide, Town Hall's lawn (live) included. **Before Level 15 can open:** Mr. Langford's look, Department 12's pages for whole properties, the apartments' and townhomes' yards.

**Version 152 is saved: Willow Crescent Park, Maple Market Westbridge and Bridge Square, finished (2026-12-28).** The square's 20 maples stand on clear trunks with the lowest leaves 8 studs up, each with a collider fitted to its trunk, and the shop's shelf ends are done. QA passed both. For Julie's eye: the planters, the cream planters and white bollards, a warmer white for the shop's walls (Interior Design's idea). Next in Studio: Level 15's jobs, switched off, played and timed.

**Bridge Square and Maple Market Westbridge's inside are saved in version 151 (2026-12-28). All three places Julie asked for on 2026-12-27 now stand.** QA walked the square and the shop on simulated phones with no blocker. Still to come tonight: the square's 20 maples on taller trunks (their leaves hang at head height over the walks and tables, and the two in the sitting area lift a player over their colliders), and the shop's green shelf ends. Known and left: a phone's auto-jump can carry a player up the fountain; they walk off again. To watch on a real phone: the view from the junction beside the square reads 2.68 million triangles, 2.16 before the square. Julie judges the planters (24 flower clumps with hedges, not the 212 first drawn), the cream planters and the white bollards from the pictures.

**Maple Market Westbridge is built and saved in version 150, with the park's flower fade and the gold outline on the next box (2026-12-28).** QA walked the shop on both simulated phones with no blocker. The outside is as Julie described it. The inside gets one more round before it counts as finished: a real till, labelled goods on the long shelf, better bread, something on the two empty walls, smaller jars. Then Bridge Square. Not checked: real phones, by bike, phones upright.

**Willow Crescent Park is built and saved in version 149 (2026-12-28).** QA walked it on both simulated phones with no blocker. Its flower fade follows in the next save. World built the lighter planting; from the same cameras it looks like the one as drawn. It adds 270,000 to 750,000 triangles to the crescent's views (the busiest reads about 2.08 million, from 1.41), because a clump of flowers costs about 8,000, not what the plan assumed. Executive Development's ruling: nothing is thinned; the beds get the fade Julie approved for the townhomes' courtyard, at farther distances (about 90 to 140 studs). Julie sees both plantings, the fade and the numbers in the morning, and her phone decides.

**Version 148 is saved, with the Maple Market fix (2026-12-28, before 01:00).** Version 147 plus the guide on the eight deliveries that put boxes away: the trail and the pin lead round the counter to the next box's place, and the step says so ("Put the produce away, behind the counter"). Gameplay played both Maple Market jobs to the end and the other six. It replaces 147 for Julie's publish. Still to come: a bright outline on the next box, then the stack of boxes you carry.

**Version 147 is saved, with the forklift (2026-12-28, after midnight).** Version 145 plus the forklift course, its credential and three jobs at Level 14, and for testers the furnished condo with kitchen A in silver. QA passed all 12 forklift checks. Julie publishes it in the morning. Known, testers only: on an iPhone 7 held sideways, Quit lies under the condo's Look switch.

**The park, Maple Market Westbridge and Bridge Square are to be built, right after the forklift's save (Julie, 2026-12-27, night).** Verbatim: "you know what to do. you can save the forklift job but i wont be able to publih until the morning, once complete here finsh the park, maple market and the downtown area". Executive Development reads "the downtown area" as Bridge Square, and the go-ahead as yes to the design's recommendations 1, 2 and 4 to 7 (five new models, Maplewood's play pieces and fountain reused, the names, the sign, the produce stands). Julie sees pictures of each, of the park's two versions too, and can change any of it. The notice board and the flower bucket stand wait for a yes. Jobs there stay at Level 17, on paper. **Level 15 next:** "got it if you happen to finish sooner than you think. start on level 15 jobs". Gameplay builds the approved ones on disk, switched off, while World has Studio; they are timed in Studio later.

**Mixed jobs at the Community Center, a new one every level or so (Julie, 2026-12-27, night).** Verbatim: "the community center you can sweep wipe down the counters and chairs and then clean windows but all the windows on the front not just two. or you can sweep. pressure clean and wipe down the tables and chairs. you can mix it up and add to over the next few levels". Gameplay plans them for Mr. Collins from about Level 15, on paper first. A window job there washes the whole front: today's limit of 90 spots a job is the likely reason only two are done, and Gameplay lists the other buildings where it cuts a front short.

**Window, sweep and litter jobs should lead you round in a sensible order (Julie, playing version 145, 2026-12-27, night).** Verbatim: "some of the sweep, window wash, garbage jobs are a little off. they are sometimes confusing because you miss windows. especially lakeside rentals or it takes you all the way out of the building to wash to windows and you could have started at the closest window and worked your way around properly". Gameplay proposes: start at the closest window by walking, then round the building one way; the pin on the next window from the start, with a count; the steps in the order that saves walking; the same for sweeps and litter. Lakeside first, then every such job from Level 11 up. Lakeside's one pane under the marquee can't be washed today, so it looks missed. Pay stays. After the Maple Market fix.

**Deliveries that ask you to stock shelves need something to stock (Julie, playing version 145, 2026-12-27, night).** Verbatim: "i did a delivery job that went to maple market and it had me stock the shelves but there wasnt anything to stock". From the code, not yet played: after the hand-over no boxes are shown waiting or in the player's hands, the places are small grey crosses behind the counter, and a box appears only once its place is done. Gameplay first rules out a plain fault, then proposes the fix for every delivery with this step (suggested: a stack of boxes that shrinks, one carried at a time, set on the real stand and shelves). Pay stays. **It also got Julie stuck** ("No, I got stuck"), so it is a live bug. Likely cause, from the code: the guide leads to the front of the counter, while the first places are behind it, out of reach. QA replays it on foot; Gameplay prepares a small fix for the guide, taken into the coming save if it is tested in time. The full fix follows in the version after.

**Cedarbrook: Pilates instead of a furniture showroom, no florist, and courts only to look at and repaint (Julie, 2026-12-27, night).** Verbatim: "dont worry about the dates. instead of a furniture showroom a pilates class. we can do the furniture from the appno florist or tennis courts. i just want to focus on cycling, rowing and running. but wecould still buold the court and not use it. maybe just have fake npcs playing and we have to repaint the courts". The list of places is in [CEDARBROOK_PLAN_REVIEW.md](CEDARBROOK_PLAN_REVIEW.md) section 3. **Approved:** "yes lets do the homes and road from westbridge side": about 24 homes with 8 floor plans, and the road and trail come in from the left side of the map. World draws the map to scale, on paper. Still open: business starting at about 17. **Rowing races, verbatim:** "i would through events with roblox and people would row together against others winning medals": crews race other boats for medals, announced with Roblox events (details in the review).

**Julie's Cedarbrook plan is in the project (2026-12-27, night).** [CEDARBROOK_MASTER_PLAN.md](CEDARBROOK_MASTER_PLAN.md) and two maps in `cedarbrook/`, from Julie's separate chat, saved unchanged. It fits the reserved land, the six districts and the Rowing Club. [CEDARBROOK_PLAN_REVIEW.md](CEDARBROOK_PLAN_REVIEW.md) lists what differs from earlier decisions. **Suggested, waiting for Julie:** Westbridge's road and the trail come in from the left side of the map; about 24 homes with 8 floor plans instead of 60 and 18; about 10 places instead of 18; business still starts at about Level 17 and grows in Cedarbrook. Nothing is built there before Westbridge is finished.

**Westbridge's last big buildings are finished on the outside only (Julie, 2026-12-27, night).** Verbatim: "i love the outside only idea". **Confirmed:** the two office towers, the hotel, the corporate campus and the three suppliers get a finished outside, at most a lobby, and jobs that work from outside; any of them can be opened up later. Finished fully: the park, Maple Market Westbridge, Bridge Square, Restaurant Row, the bank branch with the pet shop, and the small business premises. **Open:** the business park and business services; Cedarbrook's size (proposed: about half as many businesses). Julie is working out ideas for Cedarbrook in a separate chat with Claude, which this project hasn't seen.

**Restaurant Row gets four places: a café, two restaurants and one more (Julie, 2026-12-27, night).** Verbatim: "1 cafe, 2 restaurants and something else". The site is 150 × 43: about 30 wide for the café and 40 for each of the others. **Proposed, not decided:** the fourth is a bakery and ice cream shop; the shops beside the bank branch (145 × 57) are a furniture store, a pet shop and a hair salon; the west tower is offices to clean, the east tower offices over a gym. **Julie on the shops, verbatim:** "pet shop, bank branch, i feel like there is so much in westbridge. is cedarbrook going to be this big?" Read as: the site is the bank branch and a pet shop, without the furniture store and the salon. **Proposed, not decided:** Westbridge's remaining big buildings (towers, hotel, corporate campus, three suppliers) are finished outside only, with at most a lobby, and Cedarbrook is planned smaller, about half as many businesses.

**More landscaping from Level 13 on, and car care at Level 18 (Julie, 2026-12-27, night).** Verbatim, on the jobs counted by type: "we need more landscaping 13 on, and car care in 18". Today, by each job's biggest skill, landscaping has 9, 6, 5, 5, 3 and 3 jobs at Levels 13 to 18, and car care 7 up to Level 16, then 1. Gameplay proposes the jobs, mostly garden and leaf work since mowing already has the big lawns, and Julie sees the list first. **Open:** the south green mowing can't ring at 11 and 12 while Ms. Tran's first call is at 13; proposed that Mrs. Bennett asks for it. **Julie's idea for the car care, verbatim:** "some auto ideas could be the auto spa contracts you to clean 5, 6,7 differnt cars all over the city". Suggested, not decided: 5 cars at Level 17, 6 at 18 and 7 at 19. Julie adds: "they could go to the businesses and clean the employees cars too". **Deliveries and events (Julie, the same night):** "we can do food drop off at these places, linens, take a cake to the event center or office buildings even homes" and "you could do the same for town hall and the community center they have alot of land". Gameplay proposes events at the Community Center's open ground and at Town Hall for Levels 15 to 18, with food, linen and cake deliveries. For Town Hall: "the townahll event could be mainly small round high top tables under the trees with maybe a few chairs". A wedding setup: "you could do the flower decoration you have with two chairs and a table for the bride and groom and then 4 to 6 large roundtop tables with chairs". The arch, the round tables, the chairs and the high tops are all in the shared library already. And: "we dont needthe white cover with the trees at townhall but we could have something in downtown with the cover or by the bandstand. even the premier luxury car could have a small event" (the white cover read as the event tent). **Rule:** "no i want car care and events seprate": no job mixes the two.

**Two jobs move level, and no job is cut (Julie, 2026-12-27, evening).** Asked about six short or repeated jobs, verbatim: "lets move the mowing to level 11 or 12, sawyers painting move to level 17. lets keep the rest as is becasue someone could mark the jobs they want as logistics". So Ms. Tran's south green mowing opens at 11 (the mowing) and 12 (with the lake path's litter) instead of 13 and 14; Sawyer's parking space painting starts at 17 instead of 13, and the Academy's stays at 13. The deliveries all stay, for players whose Preferred Work is deliveries. It goes in the version after the coming one.

**Maple Market Westbridge's look, and jobs planned with the three new places (Julie, 2026-12-27, evening).** Asked whether it copies the first market, Julie agreed ("perfect") to: the same cream and green sign, striped awning and produce out front, on a smaller building shaped like Willow Crescent's homes, with a porch, a bench or two facing the park, and a small inside (counter, drinks cooler, a few shelves, a bakery rack). And: "also think about the jobs we can use at these places". Gameplay lists the jobs for the park, the market and Bridge Square while World designs them, so the work areas are in the plans from the start. Julie sees both together before anything is built. **Julie's own job ideas, verbatim:** "walking the dogs in the park, cleaning downtown pressure washing, leaves painting if needed whiping down the sitting area in the downtown". **Proposed, not decided:** to keep Level 15 near 69 jobs, the trail's lawn moves to 16 with the five dogs, and the Green, the park lawns and the new places' jobs go to 17, where only about 53 jobs are left once Level 11's stop ringing.

**The outdoor spaces and the corner shop are next to build (Julie, 2026-12-27, evening).** Verbatim: "lets build the outdoor spaces and the corner shop". **Confirmed:** the neighborhood park inside Willow Crescent, the corner shop, and Bridge Square. World designs them in that order and shows Julie pictures of each before anything goes into the map. The shop is Maple Market (Julie: "can it be maple market?"): the second, small store of Mr. Russo's grocery on Main Street, called "Maple Market Westbridge" on the phone and the map. Its counter is run by Ms. Pham (Julie: "no lets go with pham becasue sterling could be a cafe if were going to have one in downtown'"). Ms. Sterling is kept for a downtown café, in Restaurant row; that café is an idea, not planned yet. The two business buildings (22 and 25), which I had suggested first, come after; Level 17 needs them.

**Level 14 to 15 takes 6,500 XP (Julie, 2026-12-27, evening).** Verbatim: "6500 xp" (I had proposed 6,000). It goes in with Level 15. Julie also asked "what buildings are left to build". From Studio and the blueprint, still planning blocks in Westbridge:
- Downtown: Restaurant row (17), Shops and the bank branch (18), the two office tower sites (19, 20), the Hotel and event venue (21), the three suppliers on the infill blocks (33 clothing, 34 bicycle parts, 35 printing and signs), and Bridge Square (15, a plaza).
- Business District: Small business premises (22), Business park (24), Business services (25), Corporate campus (26).
- Residential: the corner shop and the neighbourhood park (30).
- Reserved only: the training annex (16a) and the commercial fleet yard.
- The insides of the homes after condo A2.
Level 15 needs none of them. The business at Level 17 needs 22 and 25.

**The kitchen gets three metal finishes: gold, chrome and silver (Julie, 2026-12-27, evening).** Verbatim, on the pictures of kitchen A: "i like the gold and chrome kitchen look", then "and silver". Read as: a player picks one of the three. Silver is what's in now and stays for the coming version. Gold is all gold, the fridge too (Julie: "no i likethe gold fridge"). Interior Design makes the three; Julie sees pictures after the save. Not decided: whether a finish costs money, and how much. Also from Julie: "when i logged on today it bumped me to level 14", so a real save has moved from 13 to 14.

**The forklift goes live in the next version (Julie, 2026-12-27, evening).** Verbatim: "can you make it live so i can do it on my phone? i am the only one playing". It used to wait until Julie had driven it in the testers' "Drive test"; now the course, the credential and the three forklift jobs open with Level 14 (Levels.FORKLIFTS on), and Julie judges the steering in the live game. Gameplay switches it on after QA's condo turn, QA plays it, then the save. The planned pay stands ($375 Produce, $315 Junction); lowering it later needs Julie.

**Kitchen A is approved for the first condo (Julie, "kitchen a", 2026-12-27, evening).** Built from parts: white shaker fronts, round bar handles on posts, steel in a smooth neutral gray (Julie approved it from pictures with a brushed, warm metal; that read brass on the simulated phone, so it changed the same evening; Julie sees the new finish on the visit), a full-width black oven centered under the cooktop and hood, one marble top with the sink set in and a plain edge. The condo's limit goes from 300 to 320 parts for it. The table with four chairs, the bed and the condo as a whole wait for Julie's visit. Next: QA tests the visit, then the save.

**Version 145 is live (Julie, "Published it", 2026-12-27, evening).** Interior Design's turn in Studio has started: two kitchens to choose from, the bigger oven, four chairs, smooth walls and the testers' walk through condo A2. Home buying's server part and phone pages are on main, switched off (Levels.HOMES_FOR_SALE false), not in Studio. The part that draws a bought home's look is on branch interior/home-buying, approved by Gameplay and Department 12; it lands after the condo's save.

**Version 145 is saved and ready for Julie to publish (2026-12-27, evening).** New since 142: Lakewalk Realty's office, the Buy button on phones, the run club notice clear of the Level pill, and a fix so a home's layout isn't lost if a save names a home the game doesn't know. QA played it (docs/gameplay/VERSION_144_QA.md); nothing of home buying, the condo or the forklift shows to players. Open from QA: a real phone, and a home coming back in a new session. After the publish, Interior Design's turn: the new kitchen, the bigger oven, four chairs, smooth walls and Julie's visit to the condo.

**Smooth walls are approved, and Julie will visit the condo before the decorating spots are final (2026-12-27, evening).** Verbatim: "smooth walls and 6 spots to decorate i will have to see it in person becasue i may add more". So paint is the smooth finish, in the homes and on World's paint board, same 12 colors. The six spots (five on the walls, the chest's top) are a starting set. After the new kitchen, Julie walks through the furnished condo A2 on Grind Line Test, through the testers' door that's already there; other players see nothing new. The finished condo and the four new pieces are approved or not after that visit.

**Lakewalk Realty's office is approved, and the first condo is ready for Julie to judge (2026-12-27, evening).** Julie, on the office's pictures: "lakewalks office looks great" (main b4a0614). Version 144 is a safety save, not for publishing: version 142 plus the office, the Buy button on phones, the home fix, the run club notice clear of the Level pill, and the condo's 13 models, hidden. QA plays it now; then a save for Julie to publish.

*With Julie (pictures in captures/interiors-2026-12-27-retake/, not committed), all recommended yes:*
1. Smooth painted walls instead of the plaster finish. After a yes, Interior Design's list and World's paint board change together.
2. The first condo as pictured, once its small flaws are fixed: gray-looking kitchen fronts, a dark strip under the blinds, khaki-looking wardrobe and chest.
3. The four new furniture pieces, and making them in the other two looks (8 more models). Their prices come later.
4. Players may hang pictures in the condo's five wall places and decorate the top of the chest.

Different from the approved list, and told to Julie: side-by-side fridge doors with a water dispenser; one chair on each side of the table; the dressing table's mirror in the middle.

*Julie on the pictures, verbatim:* "the table for four ismissing 2 chairs and the oven looks weird. it think it should be bigger and centered under the stove". So the table gets four chairs, two along each long side, and the oven fills its whole unit with the cooktop and hood centered above it. Interior Design makes both in its next Studio turn, after the save.

*And on the kitchen, verbatim:* "we could definitely do better on the kitchen it looks like water color". The whole kitchen is redone: crisp white fronts, clean stainless steel, one stone worktop. Interior Design compares a cleanly built version with a better generated one, pictures to Julie. So questions 2 and 3 above wait for that; 1 (smooth walls) and 4 (decorating places) can be answered now.

**Version 142 is live, and the first condo's 13 models are approved (2026-12-27, afternoon).** Julie: "published". To "May we make and upload the 13 kitchen, bath and furniture models?": "Yes, make them". The list is FLAT_A_INTERIOR.md, section 4. The wardrobe, chest of drawers, dressing table and table for four are samples: Julie sees pictures before players get any of them, and before their other two looks are made. Next in Studio: World (Lakewalk Realty's office), Department 12 (the Buy button on phones), Gameplay (the home fix, Junction's van), Residential and Interior Design (the first condo), QA, then a save. Live now for Julie to try: the testers' "Drive test" with the yellow forklift.

**The home buying pages are approved; paint, floors, bed and sofa cost money; what a home is worth later is open (2026-12-27, afternoon).** Julie, verbatim: "i love the home buying pages!!! i think it should give them back more money because of appreciation. but i need to think about this because i feel like it should become possibly a real estate deal where someone could buy it. im not sure how it would work though. to be honest i think the paint, floors, bed and sofa should cost money".

*Decided:*
- The phone pages may be built as drawn (captures/home-buying-phone-2026-12-27/), with the changes below.
- **No welcome gift.** This replaces point 8 of the plan's section 9 (choice B). Paint is $50 a room, a floor $100 a room, the sofa $200 and the bed $250, the prices they already have. The home still comes with plain walls and floors, kitchen, bathroom, laundry, lights and blinds, and the player's own furniture moves in.

*Open, Julie is thinking:* a trade-in that gives back more than was paid, and selling a home to someone. Nothing is built for either yet; the trade-in's amount stays in one place in the code so it can change.

*Proposed by Executive Development, not approved:*
- A home gains 5% of its price for each level its owner gains while owning it, up to 25%. A $20,000 condo bought at 16 is worth $22,000 at 18 and $24,000 at 20. Waiting or buying and selling in circles earns nothing.
- Selling: Mr. Lockwood finds the buyer, one of our customers, so it works for a player who is alone. Later, perhaps, another player buys the home as decorated, at a price the game sets, so cash can't be handed between accounts.
- Homes stay game cash only; the game can't pay out Robux (HOME_RESALE_ROBUX_RULES_NOTE.md).

*Still waiting for Julie:* the 13 models for the first condo; the two dog walks' pay raises.

**Version 142 is saved, for Julie to publish (2026-12-27, 14:15).** It is version 140 plus:
- the dog walks at Levels 10, 11 and 13, switched on: Four-Dog Walk $375 / 215 XP, Lake Dog Walk $345 / 245, Neighborhood Dog Walk $345 / 245, as approved;
- the Paint Sprayer on sale at $1,000 from Level 14;
- the Laundry Collection at $220 / 180 XP (was $250 / 205), by the rule Julie approved; the Linen Round and the Fleet Wash Route were timed too and keep their pay;
- a longer reach on the Fleet Wash Route, so the free sponge gets every mark;
- Fernway's other three hard hats and the samples board;
- the yellow forklift, off for players until Julie has driven it, and the dogs' matching bowls, hidden until Level 16's visits.

QA played it on the phone simulator and all of it passed (docs/gameplay/DOG_WALKS_QA.md, main fba1d16). Not checked: two players at once, a real existing save, a real phone. For Department 12: on a phone the sprayer page's Buy button sits mostly under the home bar until the page is scrolled. To watch: once, with QA's test driver only, the character dropped under the map beside Junction's van and came back at home; not repeated, cause unknown.

**Home buying is approved, with the Level 15 lines and the pay rule for three timed jobs (2026-12-27, midday).** Julie, verbatim, to three numbered questions: "1. yes too all. i was thinking maybe down the line they could sell there homes for cash or robux and they would get a portion of the money. 2. yes it starts planting the business seed 3. yes".
**Confirmed:**
1. All nine points of docs/world/HOME_BUYING_PLAN.md, section 9: several owners per address, each with their own rooms; condos at 16, townhomes at 18, houses at 20; $20,000 and $28,000 condos, $45,000 townhome, $80,000 house, game cash only; when moving up, trade in the old home for everything paid or keep both; the studio free forever and the player picks the home they start in; the five customers' homes not for sale, Ms. Young in flat A1; Mr. Lockwood the realtor upstairs at Lakewalk Realty; first paint and floors free on day one, with a bed and sofa for anyone without; $50 a room for paint and $100 for a floor, with the 12 paints and 9 floors on the color sheet.
2. The six lines about a company in docs/gameplay/LEVEL_15_IDEAS.md, section 1, as written.
3. CollectionRouteFour, LinenRoundFour and the Fleet Wash Route may be repriced, up or down, by the approved $125 a measured minute and its XP rule, once ridden for real. Julie sees old and new figures before publishing.
**An idea for later, not planned or priced (Julie's):** players sell a home for cash or Robux and get part of the money. It is separate from the trade-in, which gives everything back. Paying players Robux has to be checked against Roblox's rules first; homes stay cash only for now.
**Still to be shown to Julie first:** the 3D looks of Mr. Lockwood, Ms. Costa and Mr. Langford.

**The yellow forklift, and one bowl design for the dogs (2026-12-27, 11:40).** Julie, on T&L's pictures: "yellow and the dog bowl with food in it should be the dog bowl for both food and water". **Confirmed:** the yellow forklift; the food bowl's shape for both bowls, one with food and one with water. Then, minutes later: "Paint sprayer for $1000": **the Paint Sprayer is approved as pictured, at $1,000 (it was $900), on sale at Level 14 in the next version** once Gameplay has bought and used it in Studio. T&L gets one short Studio turn after Gameplay's dog walks and before QA: the yellow forklift goes in under its working name (still switched off for players) and the matching water bowl is made, with a picture for Julie.

**The samples board is approved, and the forklift's Studio turn is done (2026-12-27, late morning).** Julie, on the samples board's pictures: "Yes, keep it" (brown bark mulch, green turf; main e53d64d). With the four hard hats it is in Studio's Edit, not saved, and goes in the next version. T&L (10:27, main b4d584d): the Academy's three stages and the three forklift jobs all finish in Studio with a test driver, and the phone's buttons work in the simulator; not tried on a real phone, with two players or outdoors. Two forklift looks (yellow and white), the Paint Sprayer and the dogs' two bowls are made and hidden. **Waiting for Julie:** yellow or white (T&L recommends yellow), and whether the sprayer and the bowls are approved as pictured. Once a color is picked, T&L needs a short Studio turn before the save, so Julie's phone test shows the new forklift. Now in Studio: Gameplay (the dog walks), then QA, then the save.

**Version 140 is live (saved 2026-12-27, 08:40; Julie: "Published it").** Version 139 plus two washing fixes found by the morning's extra testing: the tallest players couldn't clean a window's lowest row (fc2d954, in the live game too), and a box truck's roof edge needed a hop (357162c). All the new Level 14 jobs have now been played to the end. Still open: the two four-stop rounds timed by bike (their pay rests on worked-out times), the park spot on the Level 10 dog walk, and the low frame rate at street level in Studio (16 to 28, cause not known, not measured on a phone). After the publish: World (the three more hard hats; the samples board with the town's own mulch and lawn, Julie: "yes update the colors and lets see how that looks", then a picture), then T&L (the forklift, the Paint Sprayer and the dogs' bowls, hidden until Julie has seen pictures), then the dog walks.

**The night's work and the hard hats (2026-12-27, morning).** Version 139 is saved (07:07), not published: Level 14's 66 regular jobs on (forklift off, Paint Sprayer not on sale), office B as Fernway Property Care with Mr. Langford's office, one hard hat sample, Market Street's crosswalk. QA (LEVEL_14_QA.md) finished 18 of the 19 new jobs at the config's pay. A real fault found and fixed on main (fc2d954): the tallest players couldn't clean a window's lowest row, in the live game too. It goes into the next save once QA has played it; that save is the one to publish. Still being played: the Collection Route by bike (its time and LinenRoundFour's were worked out, not ridden) and four five-car details. Not done: the realistic forklift, the Paint Sprayer, the dogs' bowls, the dog walks. **Julie saw the hard hat sample: "Yes, add them"** (the other three). They go in after Julie publishes. Office stores stay low cupboards; a door from the corridor needs Julie's yes, if a job ever needs the cart.

**Julie's answers for the night's work (2026-12-27).** Leaving for about 8 hours: "can you make sure everything is built, tested and ready for the morning?" To three
numbered questions, verbatim: "1. yes 2. yes ( could this also be a paint job?) 3. yes". **Confirmed:**
1. The realistic forklift, the Paint Sprayer and the dogs' food and water bowls may be made and uploaded. They stay hidden from players until Julie has seen pictures.
2. One painted crosswalk on Market Street, with curb ramps, for Level 13's dog walk. No plants or trees come out.
3. Level 14's 66 regular jobs may be switched on in the next version if they pass testing, without waiting for the forklift. The forklift course and its three jobs
   open after Julie has driven it on their phone; the Paint Sprayer goes on sale after its picture.

**Julie's idea:** repainting the crosswalk as a paint job. **Proposed:** a Level 15 job built from the bike lanes' painting, where the Paint Sprayer helps too; the
crosswalk itself is there from the start, so the dog walk never waits for it. Not planned or priced yet. Publishing stays Julie's.

**The three offices on Commerce Way are approved (Julie, 2026-12-27).** Asked "Use these setups for Langford's, Lockwood's and Costa's offices?", Julie, verbatim:
"Yes, all three". The setups are sections 9 and 10 of [OFFICE_PARK_FURNISHING.md](OFFICE_PARK_FURNISHING.md): each upstairs, a name plate beside the door, touches on
desks and walls only, no furniture out; the computer and chair slide over a little in each. **Order:** Mr. Langford's goes in with office B's Studio turn.
Mr. Lockwood's and Ms. Costa's follow Julie's answers on the home-buying plan, because the floor plan, paints and floors shown there come from it.
**Not covered by this yes:** the list of paints and floors, their prices, and the people's 3D looks.

**Ms. Costa is Lakewalk Realty's interior designer (Julie, 2026-12-27).** Verbatim: "i was thinking costa too". The picture comes from Julie's folder of 68
ready portraits for later characters (listed in the portrait register). Julie chose the close square cut; it is uploaded and Roblox shows it (97240490811114).

**Level 15's ground checks are done: all 20 Town Hall windows can be reached with nothing moved (World, 2026-12-27).** Read-only, in Edit; not
yet tried in a Play. The longer pole alone reaches 19 windows but would stand the player in a flower bed at 4 of them. **Chosen (Executive
Development, inside Julie's "all the ground floor windows"):** Gameplay's code picks spots on the ramp and the forecourt instead, so no plant,
bed or railing changes. **Lawns measured, in marks:** bandstand 988, trail strip west of the bridge 1,084, the park's outer lawns 826 (its front
lawn adds 261), Community Center 696, the green 1,671. The green is 26% bigger than estimated; it is mown whole, with no strip left
uncut, so its time and pay (estimated at $440) are set from the timed run under the pay framework. The figures: World's level15-lawns-2026-12-27 notes.

**Julie: Lakewalk Realty has an interior design department, and the starter condo at Level 16 (2026-12-27).** Asked "Should the starter condo
be offered around Level 16?", Julie, verbatim: "lakewalk realty can also walk them through the process of designing there new home they should
have an interior design dept inside. yes level 16". **Confirmed:** the starter condo is offered at about Level 16; the name stays Lakewalk Realty; its
office has an interior design department that walks a new owner through designing their home. **Proposed:** a designer at a desk in office A, with paint,
floor and fabric samples; the steps use what Julie already approved (paint and floors for cash, room by room; the three furniture collections;
Design Kits previewed before buying), and the Home app does the same anywhere. Townhomes at 18 and houses at 20 aren't answered yet.

**Julie: Fernway for all property work, Lakewalk Realty for buying homes (2026-12-27).** Julie, verbatim: "langford and fernway can be
the go to for mowing, landscaping, painting pretty much anything property mgmnt related. we can do the same for the lakewood realty when
they are able to buy real estate they get a call from lakewood realty and are offered to buy a starter condo / townhouse". ("Lakewood" is
read as Lakewalk Realty, the approved name.) **Confirmed:**
- **Mr. Langford and Fernway Property Care** are the go-to for property work: mowing, landscaping, painting and the like.
- **Lakewalk Realty** calls when a player can buy a home, and offers a starter condo or townhouse.

**Proposed (Executive Development):** Mr. Lockwood is the realtor, at a desk in office A, as Mr. Langford is in office B. Today's owners keep
the house jobs up to Level 14; from 15, new property work comes through Fernway. The starter condo is a flat in Linden Court Apartments at
about Level 16, the townhomes at about 18 and the crescent's houses at about 20, so homes don't compete with the helper and the business at
17. (Gameplay's older outline says 14, 17 and 19.) Levels, prices and how buying works need the home-buying plan and Julie's yes.
Residential writes it with Gameplay.

**Julie approved meeting Mr. Langford at the office, at his desk (2026-12-27).** Shown the two-step plan below, Julie, verbatim:
"i love that idea but i think he should be sitting at hisdesk". **Confirmed:** at Level 15 his first call brings the player to
Fernway Property Care, where he offers the first property in person; at Landscaping Level 8 he asks them back and offers the
work regularly (yes: 2 calls in 10; no: 1 in 10, and they can change their mind any time). He sits at his desk, not in the
lobby. **Proposed:** the upstairs office nearest the stairs, which already has a desk, his chair and two visitors' chairs, with
his name on the door. His 3D look comes to Julie first. Built with Level 15.

**Julie's three Fernway pictures are uploaded, and an idea: meeting Mr. Langford (2026-12-27).** Asked "Upload Mr. Langford, Mr.
Lockwood and the map to Roblox?", Julie: "Yes, upload all three". All three went up and Roblox shows each one: Mr. Langford
134571631716796, Mr. Lockwood 74012689022922, the map 128610120510198. The map hangs in office B in place of World's photo.
**Julie's idea,** verbatim: "what do you think about getting a call for the mowing job and it brings us to the fernway office
and mr langford and NPC says ive got this job do you want to do it regualrly?" **Proposed (Executive Development):** (1) Mr.
Langford's first call at Level 15 invites the player to the office, where he stands in the lobby and offers the first
property in person; (2) once Landscaping reaches Level 8, he invites them back and asks if they'd like the work regularly. A yes
is what brings 2 calls in 10; a no keeps 1 in 10 and can be changed at the office any time. No pay for the visit itself. No
company yet: at Level 17 the same person can be the first to ask for one. Not approved yet; his 3D look comes to Julie first.

**Version 137 is live, and Julie's answers on Level 15 and the dogs (2026-12-27).** Asked nine numbered questions; Julie,
verbatim: "137 published. langford is fine 2. yes 3. yes 4. yes 5. level 16 works 6. no all the ground floor windows. 7
no 8 yes 9 that works". **Confirmed:**
1. Fernway Property Care's property manager is **Mr. Langford.** The portrait is still to come from Julie.
2. A high landscaping score is **Landscaping Level 8** (then 2 whole-property calls in 10).
3. Maplewood's eight houses: one job, two stops, Oak Lane then Birch Court, $880, from Mr. Collins.
4. The green on Main Street ($440) and the Community Center's lawns ($470) at Level 15.
5. The big open ground beside the Community Center at **Level 16.**
6. Town Hall: **every ground-floor window,** all 20, not about 18.
7. **No rule against two mowing calls in a row.**
8. 90% of Level 15's ordinary calls come from Westbridge.
9. The dogs Pearl, Rusty, Duke, Skip, Maggie and Scout, with their owners.

Amounts are estimates until timed in Studio. **Decided by Executive Development under the approved framework:** Level 10's
Four-Dog Walk gives 215 XP, not 220, so Westbridge's jobs keep their 10% lead. Next in Studio: Gameplay's Level 14 timing.

**Version 137 is saved: the three tree changes, ready for Julie to publish (2026-12-26, about 23:55).** Version 135 plus 7 Birch
Court's big maple out, its dogwood on the grass and the lighter setting for far single trees. Earlier entries call it
version 136; Roblox numbered it 137. QA passed every item (PRE_SAVE_PASS_NEXT.md section 29), and the red house whose
railing was missing in one picture was only still loading. Level 14's scripts and office B's Fernway touches aren't in it.
Next in Studio, once it's published: Gameplay's Level 14 timing.

**Julie approved the Fernway touches for office B (2026-12-26, late evening).** Shown pictures of the second office and
the list of touches, and asked "Add the Fernway touches to this office?", Julie, verbatim: "Yes, add them".
**Confirmed:** section 9 of docs/world/OFFICE_PARK_FURNISHING.md: the name on the lobby board, the key cabinet, two
ferns, the property map, the crew schedule, four hard hats, new notices, the samples board, the meeting room's new
wording. All furniture stays. **Told to Julie:** they see the hard hat's sample picture first, and the map is World's own
picture of the real neighborhoods from above. Uploading that picture needs its own yes. **Order:** World writes it on disk
now; its Studio turn comes after Gameplay's Level 14 timing.

**Julie: dog visits at Level 16, and dogs that come to work (2026-12-26, late evening).** Julie, verbatim: "level 16
works. maybe even someone at the office brings there dog to work and they want you to walk it. not just from the
homes." **Confirmed:** the five dog visits go to Level 16. **Julie's idea:** walk a dog that somebody brought to the
office. The plan's lake walk at Level 11 already works this way (Mrs. Bennett's dog at Town Hall, Ms. Tran's at the
club plaza). **Proposed:** Level 17's two dogs come from the office park, Lakewalk Realty and Fernway Property Care.

**Julie's idea: dog visits (2026-12-26, late evening).** Julie, verbatim: "another idea is you have 5 dogs in a
neighborhood you have to take outside to go potty and then feed them". **An idea, not approved as a job yet.**
**Proposed:** one job of five short visits in one neighborhood: let the dog out into its yard, wait while it finds a spot,
bring it back and fill its food and water bowls. Nothing messy is shown (as with the truck stop). It sits at one of the
levels without a new walk (12, 14, 16 or 18; Executive Development suggests 16). Gameplay plans it with the walks.

**Julie: smaller dog walks are fine, and a walk where dogs join and leave (2026-12-26, late evening).** Told that going
from four dogs to two could feel like a step down, Julie, verbatim: "its not that its a step down its life and we cant
always have the huge jobs. you want to make your customers happy. I think adding time or we could also do it where we
pick up one dog. then a second. drop dog 1 off and pick up dog 3 then drop off dog 2 and then back to dog 3. maybe one
dog cant walk as far". **Confirmed:** a later level's job doesn't have to be bigger; keeping customers happy is the point.
**Julie's two ideas for the walks:** more time, or dogs that join and leave along the way because one can't walk as far.
**Proposed:** Level 17's two dogs get a longer walk; Level 19's three join and leave in turn, never more than two on the
leash. Pay goes by the time it takes, under the approved framework.

**Julie: dog walks at Levels 17 and 19 too (2026-12-26, late evening).** Julie, verbatim: "level 17 2 dogs, level 19
3 dogs so they stay in the loop". **Confirmed:** 2 dogs at Level 17 and 3 at Level 19, so dog walking keeps ringing.
The full ladder is now 10 (4 dogs, Maplewood), 11 (2), 13 (3), 15 (4), 17 (2) and 19 (3). **Proposed:** 17 and 19 get
routes of their own, longer or somewhere new, so fewer dogs still earn a Level 17 player fair pay under the approved
framework. Each is planned and built with its own level.

**Julie: dog walks at Levels 10, 11, 13 and 15 (2026-12-26, about 23:35).** Shown the three walks as new, Julie,
verbatim: "level 10 is good and approved. we could have the same level 11- 2 dogs, level 13- 3 dogs and level 15 -
4 dogs." **Confirmed:** the Four-Dog Walk at Level 10 as planned ($375, 220 XP, once timed); Westbridge's walks grow
with the level: 2 dogs at 11, 3 at 13, 4 at 15. This replaces the four-dog Neighborhood Dog Walk at Level 12.
**Read as (Julie told, to correct if not):** Level 11 is the Lake Dog Walk; 13 and 15 are the walk round the new homes.
**Proposed:** no new breeds yet; pay and XP by the approved framework once timed; built after Level 14's jobs are timed,
the Level 15 walk with Level 15.

**Julie's answers on Level 15, the helper and the trees (2026-12-26, about 23:20).** Asked eight numbered
questions; Julie, verbatim: "1. yes 2. are these new? 3. yes 199 robux level 15 and 16 $15000 level 17. 5.
Yes, about one in every ten calls unless you have a high score for landscaping then 2 out of 10 calls  6. yes
i like this idea 7. yes all three, plus the giant grassy areras in maple wood by the park and by the townhall.
could also get 5 to 9 houses in maplewood too 8. leaves, mowing, all windows that you can reach". **Confirmed:**
1. **Far single trees draw with less detail,** kept only if no view gets slower (World, branch world/tree-fidelity).
2. **Dog walks: not answered yet.** Julie asked if they're new. They are; the two old walks end by Level 9.
3. **The helper:** a person who does a third, on whole-property jobs only; the job's pay and XP don't change.
   **199 Robux at Levels 15 and 16; $15,000 cash from Level 17.** (This replaces the proposals of "only at 15" and
   "cash from 16".) Creating the product and putting it on sale still needs its own yes.
4. **Whole-property calls at Level 15:** Willow Crescent ($845), the apartments ($785), the townhomes ($405), about
   1 in every 10 calls, or **2 in 10 for a player with a high Landscaping skill.**
5. **The caller:** a new property manager from Fernway Property Care, which is also office B's business.
6. **Big mowing jobs:** the bandstand ($375), the trail ($405), the park ($440), **plus Maplewood's other big lawns.**
7. **A whole-property job in Maplewood too,** 5 to 9 houses.
8. **Town Hall's bigger job is leaves, mowing and every window a player can reach.** No portico wash, no litter.

**Proposed (Executive Development):** what counts as a high Landscaping skill; that "by the townhall" covers both the
Community Center's lawns and the west-end green in Maplewood and the open grass near Westbridge's Town Hall; that
the Maplewood job is all 8 houses on Oak Lane and Birch Court. Pay is estimated until timed in Studio. Level 14
comes first.

**Version 135 is live: all 33 Westbridge homes (2026-12-26, about 23:15).** Julie: "I did publish 135
already i forgot to tell you but that tree is on the sidewalk." It replaces version 129. 7 Birch Court's
big maple is out in Studio (main 870d2c2). The tree on the sidewalk is the small dogwood beside it: its
trunk is at x 20.6 and the sidewalk runs to 22.25. Read as Julie's yes to moving it, World now puts it on
the grass. Both go into version 136. Level 14's Studio turn (Gameplay) comes right after that save.

**The big maple at 7 Birch Court comes out (2026-12-26, about 23:05).** Julie: "remove the big maple
from 7 birch". It is the 23-stud maple in the front yard, beside the small dogwood. World takes it out
of the map and marks it in the builder, so a rebuild leaves it out too. Nothing else on the lot
changes. Executive Development then saves version 136, which Julie publishes in place of 135. The
dogwood's move onto the grass still waits for Julie's answer.

**Version 135 is saved: all 33 Westbridge homes, ready for Julie to publish (2026-12-26, about 20:20).** Version 134 plus Maplewood's four yard dogwoods, houses 5 and 6, and the townhomes' plant fade. QA passed every item (docs/gameplay/PRE_SAVE_PASS_NEXT.md, section 28), and all 11 script groups match main 8181ba8. The live version is 129, so publishing also brings the shop's 11 paintings, the smaller trees, all the new homes, the phone fixes and the residents' parking. Only five home doors open for now (Willow Crescent 1's front, townhome 1's front and back, the apartments' entrance and flat A2's); the others open when homes can be bought. **For Julie's phone:** the courtyard's fade and the full crescent. The two-player test still comes before anyone else plays.

**All 33 Westbridge homes stand, and Level 14 begins (2026-12-26).** Houses 5 and 6 are built with their pine and birch, and the townhomes' plants fade from 50 to 80 studs (main bf02d40 and bb924b5). In Studio, not saved yet; QA checks next, then Executive Development saves. The fade took the townhome courtyard's view from the west from 1,168,754 to 811,603 triangles; the crescent's own views are at about 870,000 to 1,600,000 now that it's full. 800,000 is Roblox's guide for 60 frames a second, not a limit, so it doesn't by itself hold a publish; Julie's phone check decides. **Level 14:** as Julie ordered ("once complete we can start on level 14"), Gameplay and Transportation & Logistics have the word, on branches until the homes are saved. **With Julie:** the lighter setting for far trees, 7 Birch Court's dogwood onto the grass, the helper (docs/gameplay/HELPER_ROBUX_EXCEPTION_PROPOSAL.md) and Level 15's ideas (docs/gameplay/LEVEL_15_IDEAS.md).

**Maplewood's four yard dogwoods are done (World, 2026-12-26; in Studio, not saved yet).** As Julie decided: 12 Oak Lane's and 5 Birch Court's moved back, so nothing of theirs hangs over a walk; 16 Oak Lane's and 7 Birch Court's stay on their spots with a crown 0.75 of its size on a taller bare trunk. Their lowest blossoms over the walk are at 7.82 and 7.96 studs, and a few bare lower limbs still cross the walk's outer edge from about 3.5 studs up; nothing there blocks a player. Builder: main 0d7791b, 591 of 591 tests. **A follow-up, not urgent:** other trees on these lots, and Maplewood's tree colliders, no longer match what the builder would make, so a full Maplewood rebuild would move them. No rebuild until they're marked.

**Level 16, and a helper for Robux or cash (Julie, 2026-12-26).** Verbatim: "yes i like that for level 16 and when we hire a helper it will be for robux in level 15 otherwise you have to wait until level 16 or 17 and pay alot of cash for the helper". **Confirmed:** Level 16 has more whole-property jobs and more hints about a business; a helper can be hired for Robux from Level 15, or for a lot of cash from Level 16 or 17. **Open:** which of the two, both prices, and what the helper does. This is a deliberate exception to the rule that Robux never saves time; everyone can still progress without it. The design is in docs/business/BUSINESS_FRAMEWORK_PLAN.md, section 0. No product or price exists yet.

**Level 15 plants the idea of a business; no business starts there (Julie, 2026-12-26).** Verbatim: "i also want 15 to start the process of becoming a business. for instance the HOA calls and says hey need all the homes yards to be mowed. or the whole apt complex. or the gardening done plus mowing at the townhomes", then, correcting Executive Development's reading: "but i dont want to syart a business at 15 i think that level 15 should be where we start planting the idea of a business". **Confirmed:** Level 15 brings calls for a whole property, and only plants the idea. No registration, fee or company at 15. **Then, on when it really starts:** "it could happen in 17", so Level 17 is the working target, and the outline's "15 start a business" no longer stands. **Proposed:** docs/business/BUSINESS_FRAMEWORK_PLAN.md, section 0. Nothing is built.

**Level 15: big mowing jobs (Julie, 2026-12-26).** While we discussed Level 15's ideas, verbatim: "we can start doing full grounds mowing at the bandstand the maplewood trails and any other large grassy area". **Confirmed:** larger, full-grounds mowing is part of what's coming, at the bandstand, along the trails and on other big lawns. **Executive Development's reading, told to Julie:** this is for Level 15, since Level 14's list is approved as it is; "the maplewood trails" means Maple Creek Trail. **Proposed later:** which lawns, times and pay, in Gameplay's Level 15 plan. Nothing is built.

**Level 14's plan is approved in full (Julie, 2026-12-26).** On the last open question, the job list, verbatim: "yes use this list". So docs/gameplay/LEVEL_14_PLAN.md stands: 66 jobs to choose from, 69 for a certified forklift operator, 19 new ones replacing 19. Building starts once all 33 homes are done; houses 5 and 6 are left. Still Julie's, later: the pictures of the forklift and the Paint Sprayer, and driving the forklift on a phone.

**Level 14: Julie's answers (2026-12-26).** Verbatim: "2. Yes, 3. Yes. 4. Yes, 5. correct, 6. this works, 7. this works, 8. you have to be certified to drive it. it can be outdoors too. no tipping 9. yes they can 10. yes please 11. it can but you can also say something like next forklift class in 7 min and ask if they want a reminder. and only do on the 15 mark or something like that. unless you think anytime isok". The numbers are Executive Development's list of 11. **Confirmed:** (2) houses 1 and 2 on Willow Crescent add painting the back fence ($315, $280); (3) 5,000 XP from Level 13 to 14; (4) Westbridge's share stays 85%; (5) the three-stage course, free, nobody fails; (6) 250 XP once, no money, and the credential for good; (7) the three forklift jobs (Produce two at $375, Junction one at $315); (8) only certified operators drive a forklift, **outdoors too**, and it never tips; (9) a more realistic forklift, pictures first; (10) the Academy's props move, a trailer gets opening doors, and matching working pallets; (11) the forklift course is open any time: Julie left that to Executive Development, who chose it because the course is 3 to 5 minutes and is played alone. **Executive Development's reading of (8), to check with the design:** a learner drives during the course only, and "outdoors" means the warehouses' own yards, not the public streets. **Still open:** (1) the job list itself, 66 jobs since Club Plaza Care moved to Level 15. **An idea for later, not approved:** "next class in 7 min, want a reminder?" for the truck courses, which already have hours. Nothing is built before the 33 homes are done.

**The trees' weight: the cause, and a correction (2026-12-26).** World's readings (captures/tree-weight-2026-12-26, group notes tree-weight-2026-12-26.md): Roblox draws every tree in full within 250 studs, and most single trees stay full beyond that too, because their meshes are on "Automatic". Set to "Performance", they draw the same within 250 studs and lighter beyond: the crescent looking north about 1,761,000 to 1,545,000, the apartment courtyard from the west about 1,336,000 to 1,170,000, Birch Court about 6,590,000 to 6,250,000. No upload; proposed, waits for Julie. **Correction:** the versions 132 to 134 entries call the 800,000 triangles a limit that holds up publishing. It's Roblox's guide for 60 frames a second, a reference and not a limit, and Maplewood read 5 to 7 million at eye level on 2026-12-14, before the homes existed (PERFORMANCE_REVIEW_2026-12-14.md). No tree fix alone brings the homes' views under it. So the homes can be published once they're finished and checked, and a real phone in the new courtyards is the measure that counts.

**Level 14: Ms. Tran's Club Plaza Care waits for Level 15 (Julie, 2026-12-26).** Verbatim: "yes lets move ms trans to 15". So Level 14 has 66 jobs to choose from, and 69 for a certified forklift operator; 19 new jobs replace 19 older ones. Her other Level 14 jobs stay. The plan's other questions (docs/gameplay/LEVEL_14_PLAN.md, section 2, and FORKLIFT_DRIVING_PROPOSAL.md, section 7) are still open.

**The last planting decisions for the homes (Julie, 2026-12-26).** Verbatim: "townhome courtyard approved fade out. houses 5 and 6 approved new trees. 16 oak lane and 7 birch court can you make them smaller and raise the trunk? moving the other waplewoods are approved". So: (1) the townhomes' plants and window boxes fade from 50 studs and are gone by 80, whole again up close; (2) house 5 gets a pine instead of the dogwood and house 6 a birch instead of the maple; (3) the dogwoods at 12 Oak Lane and 5 Birch Court move about 8 studs back in their yards; (4) those at 16 Oak Lane and 7 Birch Court stay on their spots, smaller and with a taller trunk, so the blossoms clear the sidewalk. The crescent's far beds and any lighter trees still need Julie's own yes.

**Saved as version 134, a checkpoint (2026-12-26): 31 of the 33 Westbridge homes stand.** Version 133 plus the second apartment building, its parking and the way in from Market Street. Houses 5 and 6 are left. Not for publishing yet: with the homes up, several views read over the 800,000 triangles (the apartment courtyard up to about 2,080,000), and most of that is trees, each drawn in full at any distance; one dogwood is about 134,000. World looks for the cause and a fix that keeps the trees' look up close, with pictures for Julie; nothing changes before Julie's yes. Fading the townhomes' far plants goes to Julie again together with that, since the reading has gone up. One change made while building: the bike room's two back windows are frosted right through, which took Market Street's view from 1,365,000 to 502,000.

**Saved as version 133, a checkpoint (2026-12-26): 26 of the 33 Westbridge homes stand.** Version 132 plus houses 4, 7, 8 and 9 and the phone team's small fixes (the level-up card and a call or an open phone, the paintings' loading icon, where a painting hangs, the running clubs' notice). All 14 townhomes and seven houses can be walked through by the tallest body. Left: houses 5 and 6 (two trees wait for Julie) and the second apartment building's five flats. Not for publishing until the townhome courtyard is under the triangle limit (Julie's answer on fading the far plants). The boulevard's maples stay as they are: their leaves hung over the sidewalk before too, and now cover less than half as much of it.

**Saved as version 132, a checkpoint (2026-12-26).** Version 131 plus the 11 shop paintings, the smaller trees (216 of them) and townhomes 5 to 14 standing. Not for publishing yet: the townhome courtyard is over the triangle limit until Julie decides on fading the far plants, nobody has walked the new homes, and some smaller maples on Westbridge Boulevard hang into the sidewalk (World fixes them). QA passed the paintings, the job bar's step names, Level 12's card and a leaf job and a mowing job. Next: the phone team's small fixes, the boulevard's maples, then the rest of the homes.

**The order again: trees, homes, Level 14 (Julie, 2026-12-26).** Verbatim: "Great once completed with the trees go ahead and finish the homes and once complete we can start on level 14". So the smaller trees go in first, then the rest of the 33 homes, then Level 14. The details of docs/gameplay/LEVEL_14_PLAN.md (the XP step, the forklift rules, the pay) are still proposals until Julie confirms the plan; nothing of it is built before the homes.

**Smaller trees near streets, homes and buildings (Julie, 2026-12-26).** After before and after photos (captures/smaller-trees-2026-12-26, not committed), Julie decided: "make the trees near the streets, homes, building smaller and keep the ones in the woods as they are." World makes them a quarter smaller in both neighborhoods, in the place and in the builders. It's for the look: a tree has the same triangles at any size. No tree is removed or moved.

**The offices get their own art (Julie, 2026-12-26).** Julie made the eight pictures from the prompts in docs/gameplay/WALL_PRINT_PROMPTS.md and, asked "Upload your 8 office pictures to Roblox and hang them in the two offices?", said "Yes, upload them". Four hang in Lakewalk Realty (black frames) and four in office B (walnut). They aren't sold. They go up with the 11 shop paintings; the frame models wait for their upload folder.

**Level 13 is live on Grind Line Test: version 129, published by Julie (2026-12-26).** Gameplay's one Play with it on passed (4,000 XP from 12 to 13, Level 13's calls, South Green paid at $190 plus the tip, the Road Bike bought and ridden). Studio = main 1490b74. Still to see on a real phone: the slim job bar. After the publication: the garden flowers seen from far away, the small fixes, the last 21 Westbridge homes, and the wall paintings in between.

**Level 13 opens, with one ceiling corner left for the next update (Julie, 2026-12-26).** Asked "Open Level 13 now, with that one corner fixed in the next update?", Julie said "Yes, open it". Quality Assurance's last recheck (PRE_SAVE_PASS_NEXT.md, section 24, main 125954f) passed Lakeside Event Rentals' upstairs and failed 7 Birch Court's fridge corner: with the tallest body and jump held, the head goes 0.10 to 0.20 studs through the ceiling for 0.52 to 0.89 s in 4 of 13 tries. The camera stays in the room and nobody gets stuck. The next update fixes that corner, and the restroom door that pushes whoever is in its swing.

**The order after Level 13: all the Westbridge homes, then Level 14 (Julie, 2026-12-25).** Asked "Should we finish all the Westbridge homes next, before
Level 14?": "Yes, homes first". **Confirmed with it, as spelled out to Julie:** (1) the townhomes' planting stays as approved, over the per-lot
limit, and the full rows are measured again once built; (2) the two-player test comes after the townhomes are built, but before anyone
else plays. **In Studio, once Level 13 is published:** townhomes 5 to 14, houses 4 to 9 (when the garden flowers stop drawing far away), block B's
5 flats, with a save after each group; the wall paintings have their short turn in the same period. **When all 33 stand:** the hold on the home
jobs ends, and dog walking is planned. **Level 14's plan** (docs/gameplay/LEVEL_14_PLAN.md, docs/world/FORKLIFT_DRIVING_PROPOSAL.md) has been put to
Julie and isn't approved yet; nothing in it is built before the homes.

**Dog walking comes back once the Westbridge homes are finished (Julie, 2026-12-25).** Verbatim: "you know we do need to add dog walking back in to
the job mix", then, to Executive Development's proposal: "we needthe homes ,townhouses and apt to be completed in order to add dog walking".
**Confirmed:** dog walking returns, after all the homes, townhomes and apartments are built. Nothing is built for it before that. **Why it
stopped:** both dog jobs open at Levels 3 and 4, and phones ring only for the player's level and the five below; no Westbridge walk was ever
made, though this roadmap listed dog walking for Level 11. **Proposed only, to bring back to Julie then:** a four-dog walk in Maplewood
from Level 10 and a lake walk in Westbridge, at the newer jobs' rate, with the dogs collected at their owners' front doors.
**The homes:** 12 of 33 are built (houses 1 to 3, townhomes 1 to 4, block A's 5 flats). 21 are left, all ready on disk: houses 4 to 9 (waiting for
flowers that stop drawing far away; Gameplay, on its own branch until Level 13 is published), townhomes 5 to 14 (waiting for Julie's word on
their planting and the two-player test) and block B's 5 flats.

**A slim job bar on phones (Julie, 2026-12-25).** Verbatim: "we need to do something about the active assignment pop up. it blocks your
view on the phone when doing your job, riding your bike its annoying". Asked "Should we replace the big assignment panel with the slim
bar on phones?", with a drawing: "Yes, build it". On phones and tablets the full panel shows for about 3 seconds at a new job or step, then
shrinks to one line: the place while riding; the step, the percent and a thin progress line while working; the tip's time on deliveries;
"Next step" or "Finish job" on the bar at 85%. A tap opens the full panel (pay, step, tip, Quit), and it closes by itself. Computers stay
as they are. Department 12 builds it, Gameplay reviews it (`HudController` is Gameplay's), QA checks it on a phone. It goes out with Level 13
if it's ready before QA's last tests, otherwise in the next update.

**Level 13's last times and prices (2026-12-25).** All by the approved framework: Junction's Office Windows $155 and 130 XP; Truck Stop
Cleaning $190 and 150 XP with its extra cleaning; Level 13's Travel Center inside job $470 and 320 XP; its Junction inside job $375 and
265 XP. Spa Windows stays at $220. Truck Court Cleanup stays at $250 until it's timed again: picked-up litter can come back there, which
Gameplay is fixing.

**Heads through ceilings, and the truck stop's extra cleaning (Julie, 2026-12-25).** Verbatim: "yes add the additional jobs to the
truckstop job. the same thing happens in the house cleaning jobs in maplewood. your head gets stuck in the ceiling when you are
trying to clean."
- **Confirmed:** Truck Stop Cleaning gains the two mirrors, the coffee bar and the checkout counter, and stays at $190 and 150 XP
  (one stall each had cut it to about 60 s).
- **Found (measured, not yet reproduced in the houses):** a phone player jumps automatically at furniture, and the head passes
  through any ceiling under about 13 studs. The two Maplewood living rooms are 10.
- **Before Level 13's save:** one fix for all low rooms (Gameplay), then QA's test in Maplewood and Westbridge.
- **Junction's Office Windows** is priced by its measured time, about 80 s with every window: $155 and 130 XP (was $65 and 70).

**Forklift training comes at Level 14 (Julie, 2026-12-25).** Verbatim: "i think forklift training should come at level 14".
- **Confirmed:** the forklift course opens at Level 14. It is the level's big new thing, in place of the old outline's career
  guidance, which isn't decided.
- **Already approved (2026-12-16):** the course at the T&L Academy in three stages, free and repeatable; the permanent Certified
  Forklift Operator credential; only its holders drive a forklift.
- **Built:** the Academy, its training warehouse and docks, the forklift classroom, and forklifts standing in the Commerce Park
  warehouses. **Not built:** driving, lifting, the course and any forklift job.
- **Being written:** the driving side (Transportation & Logistics) and the course, credential and first jobs (Gameplay, in Level 14's
  plan). **Julie, the same day: "Level 14, right away"**,
  to when the first forklift jobs open for players who pass. **For Julie:** the plan itself.

**Level 14's plan is being drafted (2026-12-25).** Verbatim: "Yes, draft it", to "Should Gameplay draft Level 14's full job list for
you while Level 13 is being tested?" A document only (docs/gameplay/LEVEL_14_PLAN.md), after Gameplay's Level 13 turn.
- **Confirmed already:** the two Bike Lane Painting jobs, the back fences, the Paint Sprayer ($900, its picture first), 5 cars a
  detail, work vehicles at 14 and 15, the newer customers' bunched work.
- **Not approved, for Julie to choose:** career guidance and training at the Enterprise Center as the level's big new thing (an old
  outline's idea), or another; the job list; the XP from 13 to 14.

**Julie's 11 wall paintings go in (2026-12-25).** Verbatim, after seeing both framed sheets: "yes put all 11 in and retire the old
skyline. make them available for level 11".
- **Confirmed:** the 3 frames and 11 pictures may be uploaded; all 11 sell from Level 11; Julie's City Skyline takes the old one's place.
- **As proposed to Julie:** $40 each; anyone who owns the old skyline gets the new one free; the two offices use some of them too.
- **When:** after Level 13 is published, so neither holds up the other (queue step k).

**Julie opens Level 13 (2026-12-25).** Verbatim: "yes open level 13 please", to the question "If QA's last tests pass, can we open
Level 13 and save it for you to publish?"
- **QA so far:** all 34 new jobs played to the reward. Everything passes but the truck stop's and Junction's jobs, held back for the
  fixes Julie asked for (PRE_SAVE_PASS_NEXT section 20).
- **Left:** those fixes, timed and priced; Shopping's basket for either bicycle; QA's last tests; the switch, only on a pass; the
  save; Julie publishes.
- **Executive Development's call, not Julie's decision:** the dealers' customers may call in about 8 of 10 long sessions at Level 13
  (Level 12's target is 9 of 10). Julie was told and has not objected.

**Julie played the live jobs (2026-12-25).** Verbatim: "yes to lowering the vacuum bays, i was playing and had some issues with
some of the jobs. the truckstop garbage and sweeping. when ifirst styarted i havd the garbage picker but only saw a sweeping job
but then realized i had to go in the bathrooms to clean. it was so tight getting in there to get thgarbage and then to clean the
toilets i had to quit. i kept getting stuck in ceiling. the junction glass job is missing a window and should actually include all
the windows around the left side too to increase the time and pay."
- **Confirmed:** Vacuum Bays Wash goes to $190 and 150 XP. Junction's Office Windows gets every window, more time and more pay.
- **Found:** the restrooms' stall doors swung inward and shut by themselves after 12 seconds, onto the player, and the stalls could
  be climbed onto. **Julie then: "can we remove the doors on the stalls and the doors going into the bathrom should swing out" and
  "lets make it just one stall each"**: each restroom has one wide open stall, no stall doors, and its own door swings out into the
  store (ab70d73). The job has two toilets fewer, so it's timed and priced again. Junction's glass round the corner was left out because it
  stands in the courier lane; it gets a closed area.
- **Before Level 13 opens:** both fixes go in after QA's round, and QA tests those jobs again.

**Julie approved the Road Bike and the paint roller (2026-12-25).** Verbatim: "yes approve the road bike and the paint roller."
**Confirmed:** the Road Bike sells for $2,000 from Level 13 and both rollers are used as pictured, when Level 13 is switched on.
**Left before Level 13 opens:** QA's sign-off (running), its fixes with the last small changes, Julie's yes to open it, then the
save and her publish. **Julie's paintings:** all seven wall prints are made; framed pictures come to her before any upload.

**The Road Bike and the paint roller are ready for Julie to see (T&L 0ffc7b4, Gameplay 83df668, 2026-12-25).** In Studio, not
saved. The Road Bike rides at 29 with the basket and panniers, and deliveries work on it; a loaded player now has to deliver before
switching bikes. Both parking painting jobs are timed (76 and 75 s with the standard roller: $155 and 130 XP stay). 38 parked cars
stand on their wheels; the last five vehicles follow (e8b221a and T&L). Also fixed: a tool could be left floating behind the player.
**For Julie's yes:** the bike's look, before it goes on sale at Level 13 for $2,000, and the roller's look. **Then:** QA tests
Level 13.

**The second office is built, and Harvest Foods' boxes carry its name (World, 4547f48, 2026-12-25).** In Studio, not saved: office B
with its furniture (every room walked, both floors), Lakewalk Realty on office A's canopy and lobby board, the six box pictures
and the two repaired prints. Office B shows its placeholder until Julie picks its business. Each view draws less with office B
standing (the Loop 1216 to 464). **Found:** the repaired City Skyline print still looks rough up close, because its frame model is
bent. **Proposed, for Julie:** a new skyline picture from OpenArt (prompt 7) in a clean, flat frame.

**Julie approved both $800 kits (2026-12-25).** Verbatim: "Yes, both", to the Commercial Window Kit and the Commercial Car Wash
Kit, with their names, the time they save and their shop pictures. **Confirmed:** on sale from Level 13 at $800 each, when Level 13
is switched on; hidden until then.

**The level-up card without jobs is on main, and both $800 kits are ready for Julie (Department 12, c2e1da4, 2026-12-25).**
No card lists jobs. Level 11 shows its three tools and the running club, Level 13 the two kits; Level 12 has nothing to list, so
it says "Well done!". Also fixed: the card lost lines when its list was short. 545 tests pass; not yet seen on a real phone, and
not saved. **For Julie's yes before sale:** the Commercial Window Kit (90 s of window work becomes 61) and the Commercial Car
Wash Kit (41 s becomes 24), $800 each from Level 13, with their shop pictures.

**Julie: office B is a business the game uses (2026-12-25).** Verbatim: "we need a business that we could use within the game".
**Confirmed:** office B's company has a use in play, not only a name. **Proposed, for Julie to pick:** a property care company
(Fernway Property Care) that calls players for work at the homes and offices, up to the office cleaning gig at about Level 16 and
the larger property contracts at 28; or an interior design studio (Fernhollow Interiors) for furniture and wall prints.

**Julie: the first office's name (2026-12-25).** Verbatim: "i like lakewalk realty. thinking of something differnt for the
other". And on showing the names on the street side as well: "just over the entrance is ok". **Confirmed:** office A is Lakewalk
Realty; the names go over the entrances and on the lobby boards only, not on Commerce Way. **Still with Julie:** office B's name.

**Julie: the two repaired prints, and pictures from OpenArt (2026-12-25).** Verbatim: "you should add the 2 pictures to home
as well so they can be bought. also if you need pictures i can make them in openart you just tell me the look your going for
and the prompt." **Confirmed:** the repaired City Skyline and Botanical prints go into the offices and the homes. The home shop
already sells both ($40, Level 2), so the repair replaces the damaged pictures there. **Proposed:** six new wall prints for homes
and offices, from the prompts in docs/gameplay/WALL_PRINT_PROMPTS.md; their price and level are Julie's to decide.

**Julie: five answers (2026-12-25).** Verbatim: "yes, world can build the second office. we should definitely name them.
yes upload the road bike. yes lower the floating cars, lets add the 2 smallest painting jobs to level 13 and the other 2
to 14."
- **Confirmed:** office B is built like office A, and both get real company names. The Road Bike's four model files are
  uploaded (it stays hidden until she has seen pictures of the real model). Motor Row's parked cars come down 0.5 onto
  their wheels: 38 of the 39, the one on Economy Motors' lift stays on its pads (builders: a699d60).
- **Painting:** Accessible Parking Painting at Sawyer Lumber and the T&L Academy at Level 13 ($155 each, about), which
  makes 67 jobs, and Fence Painting stops at 13. Bike Lane Painting on Commerce Way and Gateway Drive at Level 14.
- **Still with Julie:** the offices' names, the library SUV's and sedan's clean fronts, the two repaired prints.

**Julie: the level-up card lists no jobs (2026-12-25).** Verbatim: "on the level card we do not need to list the new
jobs. i think the only thing that should go on the level card is stuff like new upgrades, vehicles, the clubs and if
there is any new wallpapers/ icon packs, clothes or ringtones". **Confirmed:** jobs, bigger routes and bigger dog walks
come off the card at every level; tools, vehicles, clubs and clothes stay, and a wallpaper, icon pack or ringtone shows if
it opens at a level (none does today). This replaces the proposed one line per customer. **Executive Development's
reading, told to Julie:** new apps, furniture, the Evening Social and Level 10's Maplewood Professional card stay too.
Level 11's card goes from 59 lines to 4, and Level 12's lists nothing. Department 12 builds it.

**Julie: Harvest Foods' box pictures (2026-12-25).** Asked "Can World upload Harvest Foods' six new box pictures to
Roblox?": "Yes, upload them". The five cartons and the wrapped load still said KEYSTONE FOODS, the name before
2026-12-19. The new ones say HARVEST FOODS with the wheat mark she chose; nothing else on them changes (World, a17e720).
They go in at World's next Studio turn, after Department 12's.

**Julie: the Road Bike's look (2026-12-25).** Shown three drawings, Julie, verbatim: "B, the club bike". **Confirmed:** the Road Bike is B, the club road bike (a new model, seven paints, wheels that turn), sold from Level 13 for $2,000. Its speed is 29, against the Cruiser's 26 (Julie, verbatim: "lets do the speed at 29"; 31 was proposed). **Still to come to Julie:** pictures of the real model, before it goes on sale.

**Levels 11 and 12: version 127, published by Julie to Grind Line Test (2026-12-25, verbatim: "Published it").** Saved 2026-12-24. It holds everything in version 126 plus Level 12's eight new jobs, the six Level 11 pay cuts and the flower bed fix. Every script in Studio equals main 6e7c10b. QA's one round passed both levels (PRE_SAVE_PASS_NEXT, section 19); its one fault, a neighbouring car taking a box in Car-Trunk Orders, is fixed (6e7c10b) and checked by Gameplay. The Commercial Pressure Washer passed, so it is on sale for $1,200.

| Level 12's new job | Customer | Pay | XP | Time |
|---|---|---|---|---|
| Plant Sweep and Windows | Mrs. Chen | $190 | 150 | 90 s |
| Hall Sweep and Windows | Ms. Vasquez | $155 | 130 | 75 s |
| Warehouse Sweep and Windows | Ms. Parker | $155 | 130 | 75 s |
| Kitchen Sweep and Windows | Ms. Moretti | $155 | 130 | 75 s |
| Yard Care: 1 Willow Crescent | Mrs. Chen | $190 | 150 | 90 s |
| Yard Care: 2 Willow Crescent | Ms. Vasquez | $155 | 130 | 75 s |
| Truck Stop Cleaning | Mr. Dawson | $190 | 150 | 90 s |
| Car-Trunk Orders | Mr. Ortiz | $155 | 130 | 75 s |

| Level 11 job with a pay cut | Pay | XP |
|---|---|---|
| Sawyer Lumber's leaves | $500 to $65 | 310 to 65 |
| Produce Forecourt Wash | $405 to $125 | 255 to 100 |
| Travel center's Forecourt Wash | $375 to $95 | 240 to 80 |
| WB Produce's leaves | $315 to $65 | 205 to 65 |
| Harvest Foods' leaves | $315 to $65 | 205 to 65 |
| Town Hall's leaves | $155 to $30 | 115 to 45 |

Left for later, none of it stops the publish: the job card covers the cash and level pills on an upright phone, and "Step outside to get your bike" covers the card's title (Department 12); one camera jump each on Block A's second-floor landing and house 1's half-landing (Residential and Gameplay); Townhome 1's bathroom basin is hard to reach for the largest body (Residential and Interior Design); a player can climb onto the ledge over Lakeside's windows (World). Not checked: a real phone, and two players at once.

**Safety copy saved: version 126 (2026-12-24, 14:28). Not published.** It holds Level 11's finishing touches: the washer on sale for QA's test, the guide's dots, houses 2 and 3's flower beds, the lamps, Level 12's four ways in with Brightwater Linen's front doors, the west lots' lines, Mr. Ortiz's five customers' cars, the Auto Spa's corner (the last purple line gone, the sidewalk carried round the road's end) and the truck stop's paper holders. Every script in Studio equals main b8640dd. Gameplay's Level 12 turn is next, then one QA round.

Mr. Ortiz's five cars add about 100 draw calls close by. Two busy views were already over the 600 guide and go from 881 to 969 (facing the cars from the Loop) and from 816 to 920 (Commerce Park's busiest); from above nothing changes. The finished library cars would add far less, once their bumpers are fixed and Julie approves them.

**Level 12's jobs go on in this publish; nine answers (Julie, 2026-12-24).** Verbatim: "go ahead and switch the level 12 jobs on so they can go through with the latest publish ( since im already level 12)". They are still played, timed and priced in Studio first.

| Question | Julie's answer (verbatim) | What it means |
|---|---|---|
| Six overpaid Level 11 jobs | "cut the pay" | Set by the framework from the measured times: Sawyer's leaves $65, Produce Forecourt Wash $125, travel center's Forecourt Wash $95, Produce's leaves $65, Harvest's leaves $65, Town Hall's leaves $30. In this publish |
| Dry Goods Run's full tip | "keep as is everyone should have a bike byt then" | Nothing changes |
| Level 13's job list | "yes" | 65 jobs, docs/gameplay/LEVEL_13_PLAN.md |
| Westbridge's share of calls at 13 | "yes 85%" | 85% |
| Fence Painting at 13 | "is there any painting we could add to level 12 or 13? paint the green bike lane on the roads? paint the handicap parking spaces (just a thought)" | Open. Gameplay proposes painting jobs for Level 13 first |
| XP saved up at Level 12 | "i dont think anything should happen with the extra xp im hoping they do not fall into that perdicament" | Read as no special rule: nobody's XP is changed or set aside |
| Length and reward of a row | "rowing should differ just like the runs anywhere from 1 to 2 min and The first two rows each hour give Fitness XP and XP, and every row gives rowing points" | Several courses |
| Rowing points for Cedarbrook | "200 which is 20 rows" | 200 |
| The boat | "A until you hit 10 rows then B" | The varnished lake boat for the first 10 finished rows, then the painted club boat |

The guide's dots passed Transportation & Logistics' check in Studio (main 2a9341e). Levels 11 and 12 now get one QA round, after Gameplay's turn.

**Brightwater Linen's hall is reached from the front doors (Julie, 2026-12-24).** Verbatim: "front doors. remove what you need to make it work". For Level 12's hall sweeping: one of the three waiting chairs and a section of the shelving behind the counter, with its linen, come out and are stored in ServerStorage (World, e32dc5b). In Studio with World's turn, walk-checked there. The van door, which removes nothing, was the other choice.

**The Commercial Pressure Washer's picture is approved (Julie, 2026-12-24).** Verbatim: "Yes, approve it". $1,200 of game cash at Level 11. Its Inventory and Shopping pages passed on both phone sizes (main 35b5814). Left before it goes on sale: Gameplay puts it on sale in Config/Items, and QA passes it at Level 11's sign-off, as a player buying it. If QA doesn't pass it, it is hidden again before the save. It goes out in the one publish with Levels 11 and 12.

**Site 23's offices are written on disk (World, ae98777, 2026-12-24).** Not in Studio: office A goes in after Level 12's save, with pictures for Julie, then office B. Three small differences from the approved sheets, accepted by Executive Development and told to Julie: the site stands 5 further north, clear of Commerce Way's sidewalk as built (48 spaces, lawn and trees kept; the green 67 of 72); the floors are level with the sidewalks; the stair has 22 steps instead of 20. After Residential rebuilds Linden Court, the office site's Market Street section is run again.

**Julie: the finished sedan and SUV need their bumpers fixed; use today's cars (2026-12-24).** Shown the finished library sedan and SUV, Julie, verbatim: "we do need to fix the bumpers especially the red one. why not use the same cars we already ahve?" **Confirmed:** the new cars aren't approved as they are; their front bumpers get fixed, the red SUV first. **Read as (Julie told, to correct if not):** Mr. Ortiz's five customers' cars are today's sedan and SUV, already in the game. The new ones were chosen because five of today's cost about 210 draw calls against about 25; Transportation & Logistics measures it before the save.

**Julie: Levels 11 and 12 in one publish (2026-12-24).** Julie, verbatim: "you can upload level 12 jobs with level 11 finishing touches". **Confirmed:** Level 12's new jobs go out in the same publish as Level 11's last changes. This replaces "Level 12 after version 124". **How (Executive Development's order):** Level 11 is checked and saved first as a safety copy, not published; then the eight jobs go in, are timed, priced and played by QA; then the final save, and Julie publishes once. A job that isn't ready stays switched off and nothing it replaces is retired. **Waiting on Julie:** the finished look of the library's sedan and SUV, before Mr. Ortiz's five cars go in (the designs were approved 2026-12-18; the finished pictures weren't answered).

**Julie: Level 13's two tools approved (2026-12-24).** Asked to approve $800 each for the better window tool and car wash kit, Julie, verbatim: "Yes, $800 each". **Confirmed:** both sell from Level 13 for $800 each. **Still to come to Julie:** each one's name, the time it saves and its picture, before it goes on sale. With the Road Bike, every Level 13 price is settled.

**Julie: the Road Bike approved (2026-12-24).** Julie, verbatim: "road bike level 13 for $2,000 is approved". **Confirmed:** the Road Bike sells from Level 13 for $2,000. **Still to come to Julie:** its picture and speed, before it goes on sale. The better window tool and car wash kit ($800 each at Level 13) are proposed, not yet approved.

**Julie: the moped at Level 20 (2026-12-24).** Julie, verbatim: "moped level 20". **Confirmed:** the moped opens at Level 20 (this replaces the Level 14 reading below). Its price is set nearer the time; the $7,500 was proposed for Level 14. The faster bike comes first, proposed at Level 13. The compact car follows the moped; its level isn't set.

**Julie: rowing at Level 15 and the Cycling Club at Level 21 (2026-12-24).** Julie, verbatim: "lets start the boat at level 15 and the cycle club at level 21". **Confirmed:** rowing on Westbridge's lake opens at Level 15 (this replaces the Level 13 reading below), and the Cycling Club opens at Level 21, Cedarbrook's first level, instead of a Westbridge club at :15. The run clubs stay at Level 3 (Maplewood) and Level 11 (Westbridge). **Read as (Julie told, to correct if not):** the Cycling Club's home is Cedarbrook, so it is planned with that district. The faster bike and the moped remain the next vehicles; their levels and prices are still with Julie.

**Julie's Level 13 decisions, the offices and the flower beds (2026-12-24).** Julie, verbatim: "i think we should open a faster bike first because i think it falls in line with the cycle club. then we should open a moped. as for the boat we did discussed being able to start in westbridge so they could already get rowing points. if you have no rowing points you cant start rowing in cedarbrook. that is for experienced only. window tool or car wash equipment need to both be upgraded. yes lets start with 4000xp. i approve the office buildings. when does the run club open? yes i approve the flower beds and does it raise the triangles or is this better?" **Confirmed:** (1) the next vehicles are a faster bike, then a moped; the compact car comes after them; (2) rowing starts on Westbridge's lake and earns rowing points, and Cedarbrook's rowing needs them (this replaces "rowing moves to Cedarbrook"); (3) better window tools and better car wash equipment, both; (4) 4,000 XP from Level 12 to 13; (5) site 23's two offices as drawn (sheets 36, 37, 41); (6) house 1's flower beds for all nine houses. **Read as (Julie told, to correct if not):** the boat, the faster bike and both tools at about Level 13, the moped at about Level 14. **Proposed prices, for Julie:** Road Bike $2,000 at Level 13, moped $7,500 at Level 14, window tool $800 and car wash kit $800 at Level 13. **Answered:** Maplewood's run club is open every hour on the hour from Level 3, Westbridge's every hour at :30 from Level 11. The beds raise the triangles by about 73,600 a house (Residential, measured); about 428,000 expected on the crescent's west side with three houses, against the 800,000 reference. Before houses 4 to 9, the flowers stop drawing where they're too far away to notice.

**Julie: finish Levels 11 and 12 today, and start on Level 13 (2026-12-24).** Julie, verbatim: "great you've got your orders. finalize 11. build the 8 jobs for 12 and finalize 12 today. start thinking about level 13 and what we need to do". **Confirmed:** Level 12's eight jobs start now, on disk while Level 11 finishes in Studio. **Kept apart:** nothing of Level 12 goes into Studio until Level 11's save (version 124). **Under way:** Gameplay the eight jobs, World the four marked ways in, Transportation & Logistics the five parked cars, Department 12 the job pictures, QA the sign-off, Executive Development the toilet paper holders (in TravelCenter.luau, not in Studio). **Level 13:** a draft of what it needs is in docs/gameplay/LEVEL_13_PLAN.md; its XP, job list and any new tool go to Julie. **Site 23** is redrawn as two offices of 70 x 50 with both floors open (sheets 36, 37 and 41), for Julie's approval.

**Julie: the two houses' customers (2026-12-24).** Asked whether Mrs. Chen and Ms. Vasquez should call for the two house yard jobs; Julie, verbatim: "Yes, use them". **Confirmed:** Mrs. Chen at 1 Willow Crescent and Ms. Vasquez at 2 Willow Crescent, so no new customers or portraits. **Executive Development's decision:** the car-trunk orders don't count toward the 30% delivery limit, since nobody leaves the site. **Not answered yet:** the truck stop's cartoon touches.

**What finishes Level 12 (2026-12-24, asked by Julie).** Julie, verbatim: "go ahead and finalize 11 show me the washer picture once completed for my approval. how many level 12 jobs need to be built in order to mark level 12 jobs completed? what needs to be completed in order to mark level 12 finalized so we can move onto level 13". **Confirmed:** Level 11's remaining steps go ahead in the order in force; Julie approves the washer's picture. **The count:** 8 jobs to build (15 are built): four inside cleaning jobs, two house yard jobs, the Truck Stop Cleaning and the car-trunk orders. **Level 12 is final when:** (1) the 8 are built, with the parts they need (World's marked ways in at four businesses, Transportation & Logistics' five parked cars, Executive Development's restroom props, Residential's beds at houses 1 and 2); (2) each is timed in Studio and priced by the framework; (3) the settled list switches on in the same save (two jobs stop, six deliveries move to Level 13); (4) QA plays all 8 to the end and the call check passes; (5) the save, Julie's publishing and Julie's phone check. **Needs Julie:** house 1's bed pictures; who calls for the two houses (proposed: Mrs. Chen and Ms. Vasquez); the truck stop's cartoon touches (a stink cloud, a plunger, an "Out of order" sign). Level 13 starts after that.

**Julie settled Level 12's job list at 64 (2026-12-24).** Julie, verbatim: "why would they stop? i thought we could get jobs from current level to 5 levels back", then "stay at 5 and retire the two you mention", naming Store and Lounge Sweep and West Lot Cleanup. **Confirmed:** phones ring for the player's level and the five below it (four was counted: 62 at Level 12, but 15 instead of 21 at Level 9); only those two jobs stop at Level 12, because the Truck Stop Cleaning and the car-trunk orders take their place; Office Windows, Warehouse Front Windows and the two Forecourt Leaf Clearing jobs keep ringing. **Read as approved with it (Julie told, to correct if not):** six deliveries move to Level 13, since the 64 counts them as moved: Kitchen Supply Run, Fresh Linen Delivery, Garment Collection, Parcel Round, Produce Round and Hartwell Restock. All of it goes live with the eight new Level 12 jobs, in one save. **Principle for later levels:** no job stops early unless a new one takes its place; other exceptions go to Julie.

**Julie approved the Paint Sprayer: Level 14, $900 (2026-12-24).** Julie, verbatim: "does that mean we should upgrade the painter at level 14?", then "Yes, $900". **Confirmed:** a Paint Sprayer above the Pro Paintbrush ($450, Level 8), sold from Level 14 when the houses' back fence painting starts; about 40% less time a fence, to be measured; the same pay and XP; either brush still does the job; Julie sees its picture before it goes on sale. **Next:** Gameplay designs it with Level 14's house jobs, after Levels 11 and 12.

**Julie approved the house job steps for Levels 13 to 15 (2026-12-24).** Julie, verbatim: "yes use that plan for levels 13 to 15 and since we combined those two does that bring the count of level 12 jobs down at all?" **Confirmed:** Level 12 mowing and gardening; 13 adds the driveway and front walk wash; 14 adds painting the back fence; 15 adds cleaning inside (a furnished home first). **Answered:** the count stays about 72, since each house already had one job and mowing joined it; Gameplay's list of jobs moving to Level 13 is what brings it near 60. **Still open:** the houses, customers, number of jobs and pay for 13 to 15, when they open against the rest of the homes, and the townhomes' and condos' jobs.

**Julie: the Level 12 house jobs are gardening and mowing (2026-12-24, replaces the gardening-only reading below).** Julie, verbatim: "i think that it should be gardening and mowing if it is a level 12 job". **Read as (Julie told, to correct if not):** one job at each of the two houses, with both tasks: mow the lawn, then weed, clear leaves, plant and water the front beds; at most 5 minutes, measured. Still two jobs, so about 72 at Level 12 before others move up. **Proposed, not settled:** the later house steps move one level earlier: the driveway and front walk at 13, the back fence at 14, cleaning inside at 15.

**Julie: house gardening at Level 12 (2026-12-24).** Julie, verbatim: "Yes lets add some gardening to level 12 we could do a couple houses and we could push some level 12 jobs to 13". **Why:** Level 11 has 3 mowing and 2 gardening jobs, Level 12 has 3 and 1, and all the gardening is in Maplewood. **Confirmed:** gardening jobs at a couple of the Westbridge houses at Level 12, ahead of the other home jobs, and some Level 12 jobs move to Level 13 to make room. **Read as (Julie told, to correct if not):** two jobs, at Willow Crescent houses 1 and 2, opening once their new front beds are built and Julie has approved house 1's pictures; the four new outside jobs (leaves or mowing, and litter) at the four Level 12 customers' businesses move to Level 13. That makes about 72 at Level 12, so Gameplay proposes which others move up to come near 60; Julie sees that list before any job already in the game moves. **Proposed, not settled:** the other house jobs from Level 13, one more task a level (mowing and gardening at 13, the driveway and walk at 14, the back fence at 15, cleaning inside at 16; townhomes and condos about 15).

**Julie's answers to the eight open items (2026-12-24).** Julie, verbatim: "1. yes, 2. if you add the jobs to the houses now when you complete the other 6 do you automatically build the jobs into the home since its already been built and tested? 3. we do not need to pause a job for a run i dont want this 4. yes 5. does it matter? 6. will the offices be big enough to get inside and clean? or should we do 2 offices that are big enough to have cleaning jobs on floors 1 and 2? 7. throw pillows is cash only 8. ironwood is approved". **Confirmed:** (1) Level 12's 10 new jobs as proposed below, with car-trunk orders as way B; (3) no pausing a job for a community run; (4) the lighter window boxes on houses 3, 6 and 9 and evenly spaced back beds on all nine houses; (7) throw pillows are cash only, $30 a pair, no Robux price; (8) Ironwood is the name for Levels 31 to 40. **Answered, not decided:** (2) yes, houses 4 to 9 get the jobs from the shared house builder, each with a quick check; whether the home jobs open at the houses first is still Julie's to settle; (5) the terraces don't matter, since the back doors are locked and frosted: left as they are, no invisible guard; (6) World redraws site 23 as two larger offices with both floors open to players, Julie's own suggestion and Executive Development's recommendation. The three-office drawing (sheets 36 and 37) isn't approved; Julie approves the new drawings before anything is built.

**When the Westbridge homes are finished (2026-12-24, asked by Julie).** Julie, verbatim: "when will all the townhomes, detached houses and condos be completed? becasue there are cleaning, mowing and gardening jobs that can be added". **The count:** 12 of 33 homes are built (houses 1 to 3, townhomes 1 to 4, block A's 5 apartments); 21 are left (houses 4 to 9, townhomes 5 to 14, block B's 5 apartments). No date is given. **The order:** house 1's garden beds and Julie's yes to them, houses 4 to 9, townhomes 5 to 14 (after QA's access check, running now, and the two-player check), block B. **Asked (Julie decides):** whether the home jobs open one group at a time, the nine houses first, instead of waiting for all 33 homes (her decision earlier today). Recommended: one group at a time, since mowing, gardening, driveways and fences are all at the houses; townhomes and apartments mainly add indoor cleaning.

**Level 12: the count, and Executive Development's plan to finish it (2026-12-24, asked by Julie; the plan is PROPOSED, waiting for Julie's yes).** Julie, verbatim: "perfect so today we finalize 11. how many jobs do we currently have for level 12 and what needs to be completed for level 12 to be finalized?" **The count (from Config on main):** a Level 12 player can get 64 jobs once the next save is published (76 in version 123): 15 that open at Level 12, 43 of Level 11's 55, and Maplewood's last 6. All 15 are built, priced and passed by QA. **Approved and not built:** Julie's ladder step for Level 12 (sweep and windows in one job); the four Level 12 customers' 20 upkeep jobs (Mrs. Chen, Ms. Parker, Ms. Vasquez, Ms. Moretti); Mr. Dawson's truck stop cleaning with its restrooms; the car-trunk orders (way A or B not chosen). **Proposed:** (1) the 20 upkeep jobs become 8 combined ones, two at each of the four businesses: inside (sweep and windows) and outside (leaves or mowing, and litter); (2) the truck stop cleaning; (3) the car-trunk orders as way B, carrying orders to customers' parked cars, no car needed. That is 10 more, 74 in all, so Gameplay proposes which older single jobs step aside to stay near Julie's 60. (4) Those four businesses' 15 dock and van-area jobs move to Level 13. Their 5 single bicycle deliveries aren't built: Level 12 already has 16 deliveries. Then measure, price by the framework, QA's sign-off and the save. If the Commercial Pressure Washer is the only thing Level 11 is waiting for, Level 11's save goes without it and the washer follows.

**Is Level 11 complete? Not yet (2026-12-24, asked by Julie).** All 55 jobs are built, priced and offered in the published version 123, with both $700 pro tools, the medals, the run notices and the countdown sign. **What's left before it's called complete:** (1) the fixes from Julie's phone test in Studio and passed: the litter picker, the minimum times, the delivery card, one setting per tool (main 1db44e6 and 2e0f97b) and the guide's dots (T&L, 3f2f5c3, not on main yet); (2) QA finishes the three jobs it hasn't played to the end: Spa Windows, the portico wash and Town Hall Documents; (3) the Commercial Pressure Washer, once Julie has seen its picture; (4) the save, Julie's publishing and Julie's check on the phone. QA has one sign-off Play for it before the save. Two players at once isn't tested; that is a separate check before launch. The Auto Spa's corner and the street lamps come in the same save but aren't Level 11 conditions.

**One setting per tool: the phone side has Executive Development's OK for main (2026-12-24).** Department 12's branch phone/three-tools (ca83796, 509 tests pass; not in Studio) replaces Inventory's by-job switches with one card for each kind of tool and one choice for every job: Standard, Pro or Commercial, whichever the player owns. **Decided by Executive Development (Julie told, to correct if not):** buying a lesser tool doesn't replace a better one already in use; and an old save's by-job choices become one choice, the best tool it was using. Gameplay builds both on the server. The Commercial Pressure Washer stays off sale until Julie has seen its picture and QA has passed it.

**Julie's phone test of version 123 (2026-12-24).** Julie found, and Gameplay and Department 12 are fixing for the next save: (1) the Pro Litter Picker isn't linked to four jobs that pick up litter (the two warehouse sweeps, Apartment Cleaning and House Cleaning); (2) Produce Forecourt Wash holds a fast player at "Finishing up…" until its minimum time has passed; (3) the Dry Goods Run shows a 4 minute tip countdown and then a 2 minute one for a smaller tip, without saying so, and its card doesn't show the step to do; (4) **Julie's request:** each tool gets one on/off for every job, and the by-job switches go. Julie also had to quit a job to join the Westbridge run; whether a job can wait during a run is put to Julie.

**Julie: garden beds, the home jobs' hold and a new washer (2026-12-24).** Julie, verbatim: "yes we can make them like maplewood and they are only on hold until all the houses are built. approve level 11 commercial pressure washer for $1200". **Confirmed:** (1) the Westbridge houses get Maplewood's raised, stone-edged garden beds in front of the porch instead of the round mulch patches, planted from the start and ready for a garden job; one house first, with pictures, then the rest, and houses 4 to 9 are built that way. (2) The Westbridge home jobs' hold ends when all the homes are built (houses 4 to 9, townhomes 5 to 14 and apartment block B are still to come). (3) The Hartwell Commercial Pressure Washer, $1,200, from Level 11: the first Commercial tool, a machine on wheels with a round floor-cleaning head; pay and XP per job stay the same. **Proposed detail:** about 40% less time on large washes, to be measured; a Westbridge garden job, bigger than Maplewood's, joins the home jobs when they start. **Before it goes on sale:** Julie sees its picture, and QA passes it. **In Studio, not saved:** the Level 12 ladder; the portico wash with two windows, timed at 75 s, $155 and 130 XP (eb77c39; it was $280 and 205 on a wrong time); townhomes 1 to 4 with the lighter window boxes; houses 1 to 3 without the spare corners (fc76769).

**Version 123 is saved: all of Level 11 (2026-12-24, 00:05).** Version 123 = version 122 plus: Level 11's 55 jobs, all offered; the closed work areas' barrier (vehicles stop, people walk through) and the guide trail that goes round it; the Hartwell Pro Push Broom and Pro Litter Picker on sale at $700; the six work medals with Julie's pictures; the Home app's numbered floor plan; Shopping's flat clothes shown worn on a grey figure; and the purchase sheet that fits the bigger sideways phone. Studio matched main 1c410cc (226 scripts). **Julie published it to Grind Line Test ("Published it", 2026-12-24);** it carries versions 121 and 122 too. **QA's Play (PRE_SAVE_PASS_NEXT section 18):** the phone changes, both tools bought and used, the medals and 18 of the 21 newest jobs pass, and nobody gets stuck between the Travel Center's parked tractors and trailers. **Not finished by QA's driver:** Spa Windows, the Town Hall portico wash and Town Hall Documents; Gameplay finished all three when it measured them. **Known:** the call simulator passes 16 of 18; the rarest job type rings in about half of fifty-call sessions (goal 60%), and the five customers with only the shared detail job in 18.5% to 21.6% (goal 1 in 3). The job ladder is the fix, for Julie's decision. **Not checked:** a real phone, true frame rates, two real players. **Studio order from here:** Gameplay's short turn (the Level 12 ladder and the portico); then Residential's townhomes and houses; then QA's accessibility turns.

**After version 123 (2026-12-24).** **Approved by Julie ("Yes, use the plan", 2026-12-24) and built (main 100a938, with the portico's pane e4513bf; not in Studio or version 123; QA's simulator passes 18 of 18 at Level 11 and 16 of 18 at Level 12, where Mr. Hayes's two parcel rounds ring in about 31% of sessions against 1 in 3, accepted until Level 13's work, d51b7dd):** Gameplay's Level 12 ladder: twelve shorter Westbridge jobs stop ringing from Level 12 where the same customer has a longer job of the same kind (76 jobs become 64); Level 11 stays at 66; the five dealer detail customers get a call weight of 5, so each calls in more than 1 in 3 sessions; Levels 7 to 10 stay as they are; QA's goal for how often each job type rings (R3) drops from 60% to about 40% at Level 11 and 1 in 3 at Level 12. The twelve: Mrs. Becker's Pick Aisles sweep and Service Strip Wash; Mr. Ortiz's Staging and Pickup Hall sweep and both Dock Apron Wash halves; Mr. Sawyer's Car Park Cleanup and Yard and Staff Lot Cleanup; Mr. Dawson's two Diesel Lane Washes and Truck Parking East Half; Mr. Hayes's Rear Lane Cleanup; Mr. Delgado's Pay Lanes Wash. **Decided by Executive Development:** the Town Hall portico wash loses its east pane, because a player has to step into the boxwood bed to reach it; the boxwood stays, and the job is timed and priced again after Julie publishes. **Before launch:** tighter job speed limits on the server, with movement validation: a changed client could finish the wash jobs about twice as fast as an honest player (Gameplay's note, 2026-12-24).

**Level 11's jobs are all built, measured and offered (2026-12-23, evening; in Studio, not saved).** Main 667d0b0: 55 Level 11 jobs offered, none pending. The barrier passed T&L's Studio test (41de9f1), and the guide trail now goes round closed areas. Gameplay timed the last 21 at 60 fps (75 to 135 s) and priced them by the approved framework: the five combined jobs, the three bicycle rounds and the last 14. **Both pro tools are cleared for sale** by Executive Development at the $700 Julie approved on 2026-12-22: the grip looks right, and they save 24% to 45% of a sweep and 26% to 41% of a litter cleanup. **Julie, 2026-12-23:** "numbers" for the Home app's floor plan (Department 12 builds it), the 12 work medal pictures uploaded (2a9e254, allowed in Department 12's session), and "Wait for Level 11" before publishing, so version 122 isn't published on its own. **Jobs that can ring now (the call window leaves out jobs more than five levels old; corrected, an earlier line said 78 and 93):** about 65 at Level 11 (64 by Executive Development's count, 66 by QA's), 76 at Level 12, and 12 to 13 at Levels 7 to 10. Gameplay drafts a small ladder toward about 60 for Julie's decision, not part of the next save. **Julie, 2026-12-23: "Yes, both"** to the numbered floor plan and the clothing pictures on a figure (the jeans with shoes); Fashion approved all six pieces. **Left before the save:** Department 12's turn (six medal pictures, the numbered floor plan, clothes on a figure), both tools' switch, QA's check of all of it. **To check:** whether a player can get stuck between a parked rig's tractor and trailer at the Travel Center (Executive Development's builder).

**Version 122 is saved (2026-12-23, 16:07).** Version 122 = version 121 plus: the new phone (picture icons, Wallet, Maps and Contacts by district, Shopping with Julie's six painted pictures, Community's Events, Fitness and Achievements, 16 medals with Julie's pictures in color and grey, Messages by kind, card medals), the fix that puts the phone away after a missed or declined call, the run notices at 5 minutes and 1 minute, four more Level 11 jobs (38 offered), Level 12's nine with their added work, and serving's plates on the tables. QA passed all 12 apps on both emulators, 15 of 15 jobs end to end, and that no pending job rings. Studio matched main 31ebd31 plus Department 12's 8 files at e7faafe (254 scripts). **Waiting for Julie to publish** (it carries version 121 too). **Not in it:** the combined jobs (18aca62), the work barrier, the last 14 jobs, the six work medals; both pro tools say "Coming soon" until the brooms' grip is right and their savings are measured. **Not checked:** a real phone, true frame rates, and what other players see. **Studio order from here:** T&L's barrier test; Gameplay's measuring of everything left in Level 11; Department 12's short turn; QA; the next save; then Residential's townhomes and houses.

**Version 121 is saved, and the new phone is on main (2026-12-23).** Version 121 = version 119 plus Level 12's six new jobs (the produce, parcel and linen rounds, the laundry collection, event tear-down and event serving), the two short window jobs, and the shut pickup cages at Westbridge Produce and Sawyer Lumber. QA passed all of it in Play. Studio matched main b4e0e00 (242 scripts). **Waiting for Julie to publish.** The new phone (main 372503a) passes 471 tests and has every owner's review; it isn't in Studio yet. **Studio order from here:** (1) Gameplay puts all of main's scripts in at once, the phone included; (2) Department 12 checks the phone on both emulators; (3) World's garment rail; (4) Gameplay measures Level 12's nine with their added work, Level 11's ready ten and the ten bicycle deliveries; (5) QA's check, then Executive Development's save; (6) T&L's work barrier, then Level 11's last 14 jobs; (7) Residential.

**Julie's six districts to Level 60 (2026-12-23).** Julie sent a picture of her district list, in answer to the question of names for Levels 40, 50 and 60:

| Levels | District | Identity | Status |
|---|---|---|---|
| 1–10 | Maplewood | Traditional residential neighborhood | Built |
| 11–20 | Westbridge | Commercial, industrial and agricultural | Being built |
| 21–30 | Cedarbrook | Contemporary lakeside living, rowing and recreation | Name confirmed earlier |
| 31–40 | Ironwood | Advanced industry and business expansion | Approved by Julie, 2026-12-24 ("ironwood is approved") |
| 41–50 | Wellington | European-inspired architecture, luxury boutiques, grand estates and formal gardens | Julie's choice |
| 51–60 | Crownridge | Elite metropolitan living, corporate headquarters, finance, investments and Wall Street-inspired careers | Julie's choice |

**What it changes:** (1) six districts of ten levels each replace the unnamed concepts for 31 to 60; the reserved names Belmont and Rosewood Hills aren't on her list, so they stay unused. (2) **Rowing moves to Cedarbrook.** Her seven Rowing Club pictures are signed Cedarbrook Rowing Club (boathouse, docks, rowing machines, gym, locker rooms, café, reception), so Executive Development's proposal of boats on Westbridge's Commons Lake is withdrawn; the plan Gameplay writes covers cycling for Westbridge now and rowing with Cedarbrook. **Read as (Julie told, to correct if not).** (3) Cedarbrook's look is contemporary and lakeside, in the style of those pictures; European-inspired architecture is kept for Wellington.

**Julie: work medals, and more steps for the others (2026-12-23).** Julie, verbatim: "yes add all five but we should also have a 500 jobs completed. the all three sports only gives you a medal for 10 runs . rows and rides... what about 25, 50 and  100? what about  level 40, 50 and 60 professional?" **Confirmed:** six work medals: Hard Worker (100 jobs, Silver), a 500-job medal, Grind Legend (1,000, Platinum), Perfectionist (100 Perfect jobs, Gold), Special Delivery (500 packages, Silver), Goal Getter (all weekly goals in 10 weeks, Gold). Recognition only, past work counted. All-three-sports medals at 10, 25, 50 and 100 of each; professional medals at Levels 40, 50 and 60. **Proposed details:** the 500-job medal is Grind Veteran, Gold; the sports set is Bronze, Silver, Gold (her finished picture), Platinum; the Level 40 to 60 medals take their districts' names (Ironwood, Wellington, Crownridge; see the entry above). Prompts 32 to 43 in MEDAL_PROMPTS.md. Gameplay adds the six work medals after Level 11's jobs; the others come with their features.

**Julie approved the second apartment block's floor plans (2026-12-23).** Reported by Residential, from its session: "Approve the plans" (drawing captures/residential-12ac/60-block-b-no-dining-room.png). **Confirmed:** no dining room; the table for four by the kitchen; a bigger bedroom; a bigger bathroom with the washer and dryer in it. Interior Design passed the furniture spots. **Next:** Residential writes its builder on disk; block B still builds last, after houses 1 to 3, townhomes 1 to 4's changes, houses 4 to 9 and townhomes 5 to 14.

**Julie: the Auto Spa's two washes, and washes over 5 minutes (2026-12-23).** Julie, verbatim: "you can release the 2 jobs being held up for the autospa, if a wash takes more than 5 min dont split in two build it and move to level 12 or 13 job." **Confirmed:** (1) Spa #25 A and B (the pay lanes and the vacuum bays) are released from the 2026-12-20 hold; as asked, they're offered once the work-area barrier passes Transportation's and QA's Studio tests. (2) A wash that measures over 5 minutes stays whole, is still built, and becomes a Level 12 or 13 job. **Read as (Julie told, to correct if not):** Level 12, which players can reach today, unless it's much longer than 5 minutes, then Level 13; areas that were already separate jobs in the plan stay as they are. Each move lowers Level 11's count by one. The other three of the five held Motor Row washes are Levels 13 to 15 and stay held.

**Julie: the Events and Fitness tabs, and today's two goals (2026-12-23).** Julie, verbatim: "approve the new events and fitness tabs, i want to finish all level 11 jobs today marking level 11 completed. i aqlso want the phone to 100% updated and completed today." **Confirmed:** Community's Events and Fitness tabs as in Department 12's pictures D and E, with the dark look for the whole app; Level 11 and the phone come before everything else today. **Read as (Julie told, to correct if not):** Level 11 is complete when its remaining 34 jobs are offered, measured, priced and passed by QA, with the two pro tools, the Westbridge medal, the run notices and the Westbridge countdown sign; the phone is complete when everything approved for Levels 1 to 12 is in and passed. Business, Calendar and Camera come with their later levels. **Order in Studio:** QA's check of Level 12's six, the save, World's short turn, then Level 11 and the phone; the homes follow. **Level 12's nearly finished work continues** (Julie, same day: "i thought they were already building the 12. if they are almost complete they cancontinue with the level 12 jobs"): the nine jobs' added work, built on gameplay/level12-addwork, is timed, priced and checked with Level 11's first ten; no new Level 12 jobs start until Level 11 is done. QA's checks are not shortened. **Medal art:** Julie's 31 pictures are in assets/Medals (never committed). 27 have a painted checkerboard instead of a see-through background; Department 12 cleans copies of the 12 that today's medals need, and her originals stay as they are. **Rowing:** Julie's seven Rowing Club pictures are in assets/Rowing Club, for the rowing plan.

**Julie: the townhomes' window boxes and phone check (2026-12-22).** Julie to Residential, as Residential reports it, verbatim: "townhomes - go with the lighter boxes - phone check completed. approved". **Confirmed:** the lighter window-box flowers for every townhome, and the phone check done and approved (no readings given). **Still open before townhomes 5 to 14:** the lighter flowers and the combined stairs built and measured in Studio, and the accessibility tests QA hasn't run. She also asked for houses 2 and 3 with their floor plan, and the second apartment block's floor plans; Residential is drawing both.

**Julie approved the new Achievements look (2026-12-22).** Julie, verbatim: "i dont want medals to be its own app. i want medals to be in community and i approve the way it looks. i would like to design some different medals can you give me prompts for all the ones we will need?" **Confirmed:** the design in Department 12's pictures (medals two across, close to earning, each medal's page, three medals on the player's card, the tappable notice), inside Community's Achievements tab, with no app of its own. Julie makes the medals' artwork; the prompts for the 16 medals, and 4 ideas for later, are in [MEDAL_PROMPTS.md](../gameplay/MEDAL_PROMPTS.md). Today's drawn medals stay until hers are ready. The Events and Fitness tabs' pictures are still to come.

**Julie: the Westbridge run's notice and sign (2026-12-22).** Julie, verbatim: "i did not get the 5 min notice for the westbridge run. also are you going to put up the same sign you have for the maplewood run with the countdown?" **The sign:** the Westbridge run was built without one; Gameplay adds the same banner and countdown by the running arch, on a spot World checks. **The notice:** likely cause, from the code and not yet reproduced: it's held back during a job or a call, then shows for 8 seconds as the reward card appears, and a new job hides it. Gameplay finds the cause and fixes it within today's rules, before the ten ready Level 11 jobs. **Decided the same day,** Julie, verbatim: "i was on a job. i like the idea of a small notice for 10 sec or so and then maybe another notice 1 min before the run starts". A small notice of about 10 seconds shows 5 minutes before and again 1 minute before, during a job too; this replaces the rule of no reminders during a job. It never pauses, covers or cancels the job. The Evening Social follows the same rules.

**Julie: the phone's app plan to Level 60 (2026-12-22).** Julie, verbatim: "could the home app become realestate? or if its rental or commercial realestate that could go under business. /fleet could go under garage or business / company could go under business too", then, to the plan drawn from it: "yes use it, also the business app could transform as you progress also".
- **Confirmed:** few new apps, and the existing ones grow.
  - **Home** keeps its name and gains buying a home: My Homes and Find a Home.
  - **Business** (new) holds what the player's company owns: overview, team, contracts, their companies, rentals and commercial buildings, and the fleet. It transforms as the player progresses.
  - **Garage** holds what the player drives; Business holds the company's vehicles.
  - **Calendar** (new): contracts, appointments and events in one schedule.
  - Investments get no app: stocks in Wallet, buying companies in Business.
- **Camera** (new), confirmed the same day: asked "Include the Camera app in the plan?", Julie answered "Yes, add it". Players photograph their home, car, outfit or friends and keep an album. **Proposed, not approved:** it opens at about Level 13.
- **Proposed detail, not approved:** Business's sections at about Levels 15 (overview), 16 (team), 17 (contracts), 18 (my companies), 21 (properties) and 31 (fleet), and four looks for the app: Startup (15), Growing Company (21), Corporation (31) and Empire (41 to 60). Levels, prices and mechanics each need their own approval; Levels 31 to 60 are concepts.
- **Nothing is built.** Business comes first, because business ownership is a Level 30 launch requirement.

**Julie: Achievements stays in the Community app, and the app is reworked (2026-12-22).** Julie, verbatim, asked whether Achievements should get its own app: "we should keep it in acheivements but we can rework the community app to fix the quality". **Read as (Julie told, to correct if not):** the medals stay in Community's Achievements tab, with no new Home screen app; the whole Community app (Events, Fitness, Achievements) is reworked for quality. Department 12 sends pictures of today's tabs and the reworked ones for her approval before building. The events' times, rules and rewards, Fitness and earned medals don't change.

**Julie: two tools, a medal and the Achievements section (2026-12-22).** Julie, verbatim: "i think we need to fix the achievements sections. i do like the known around westbridge medal. and we should add the broom and picker to the to buy list." **Confirmed:** a pro push broom and a pro litter picker on sale from Level 11 (put to her at about $700 each); the "Known Around Westbridge" medal: gold, for finishing a job for each of the 12 Level 11 customers, recognition only, past jobs counted; and the Achievements section is to be fixed. **Assigned:** Gameplay builds the three with the ten ready Level 11 jobs; Department 12 draws a proposal for Achievements first (where it lives, a layout for many medals, medals on the player's card), for Julie's approval. **Put-away props (Executive Development's detail):** the catering buffet's two tables on the bandstand and Star Laundry's second rail are out only while their job is on, so no scenery changes.

**Julie's order for finishing Level 11 (2026-12-22).** Julie, verbatim: "perfect go ahead and complete the level 12 jobs your working on and then lets finalize the ten that are ready to be built and then complete the ten bicycle deliveries. once these are done we will finish the final 14. would anything else for level 11 need to be added? skills, vehicles, anything?" **Confirmed order:** the Level 12 work in hand; the ten Level 11 jobs ready to build; the ten bicycle deliveries; the last 14, with the work-area barrier. Gameplay was sent it. **Checked beyond the jobs (Config, 2026-12-22):** nothing Level 11 needs in order to work is missing. The seven skills cover all its work, and the bicycle, basket and rack cover its deliveries. Two gaps: no equipment, clothing or furniture unlocks after Level 10 (the last tool is Level 9's), and sweeping and litter pickup have no upgraded tool at any level. No achievement marks Westbridge either. **Proposed to Julie, then approved the same day (above):** a pro push broom and a pro litter picker that unlock at Level 11, about $700 each, and one Westbridge achievement. **Recommended for later:** cars (the first, a compact car, is proposed for Level 12) and advanced courses.

**What Level 11 still needs (Executive Development's count, 2026-12-22, from the inventory's rows after Julie's moves).** Julie published version 119 to Grind Line Test (2026-12-22; Residential asked "Is version 119 published to Grind Line Test?" and reports the answer as "Yes, it's published"). 34 of 68 jobs are built. The other 34: 10 with nothing in the way (checkpoint 3's 7 that aren't Spa washes, Sawyer's sweep, and decision 8's 2 window jobs at Town Hall and the Spa); 10 bicycle deliveries, built on gameplay/bike-deliveries, to be measured, priced and switched on; and 14 waiting for the work-area barrier (6 dock-apron washes at Produce, Harvest, Sawyer and Junction, the Travel Center's 2 diesel lanes and 2 truck-parking halves, Junction's rear lane and truck court, and the Spa's 2 washes). Wave B's 51, the Academy's, the trail's and the work vehicles are Levels 13 to 15; the four Level 12 customers' are Level 12. Nothing in the 34 waits on a decision of Julie's.

**On hold until all the homes are built (Julie, 2026-12-24): the Westbridge home jobs (2026-12-22).** Julie to Residential, as Residential reports it, verbatim: "lets hold off on these for a min". House cleaning, fence painting, neighborhood fence painting, the driveway pressure wash and their three decisions wait until she says otherwise. The homes themselves and the offices are not part of the hold.

**Julie: Westbridge's homes and offices as job sites (2026-12-22).** Julie, verbatim: "we will add cleaning the residences, fence painting, neighborhood fence painting, drive way pressure wash when the homes are built plus we have office space to build as well". **Confirmed:** once Westbridge Residential's homes are built: house cleaning, fence painting, neighborhood fence painting (several homes) and driveway pressure washing, all on Maplewood's existing mechanics; office space is still to be built, for the full office cleaning gig. **Proposed:** levels and customers in Gameplay's ladder plan; Residential says what fences, driveways and rooms each home type offers (any outside change to Julie first); World places the offices in its Downtown and Business District plans.

**Julie's job ladder for Levels 11 to 16 (2026-12-22).** Julie, verbatim: "were not making new jobs every level. we are adding onto the jobs / skills we already have. we will start bunching more jobs together such as an office cleaning gig where they sweep, clean trash from the parking lot, wash the windows, pressure wash the parking lot and sweep leaves. probably level 16 but you work your way up. level 11 clean windows or sweep or clean leaves or pressure wash. level 12 sweep and clean windows. level 13 sweep, clean windows, clean trash in parking and so on" **Confirmed:** no new kinds of job each level; a site's gig adds one more existing task per level: Level 11 one task; Level 12 sweep and windows; Level 13 sweep, windows and parking-lot trash; up to the full gig (sweep, lot trash, windows, pressure-wash the lot, leaves) at about Level 16. This replaces the reading of the entry below as separate new jobs. **Proposed (Gameplay):** the rungs for Levels 14 to 16, which sites, the multi-task mechanics (any new framework flagged), pay by the framework, and the new counts.

**Julie: Wave B's seven-customer jobs move to Levels 13 to 15, bunched (2026-12-22).** Julie, verbatim: "it sounds to me like ms trans and mrs ingrams jobs can be bunched and moved to 13 to 15. jensen turner and ellis all need cleaning. id like to turn these into bunched jobs for 14 and 15. i think all sweep and windows could be bunched for level 13. basically all these jobs need to be moved to 13 to 15 and you can make them harder and add more as you level up." **Confirmed:** the 51 jobs of Ms. Tran (27), Mr. Turner (5), Ms. Jensen (5), Mr. Ellis (4), Mrs. Ingram (4), Mr. Quinn (3) and Ms. Young (3) leave Level 11; sweeps and windows bunched at Level 13; Turner's, Jensen's and Ellis's cleaning bunched at 14 and 15; Ms. Tran's and Mrs. Ingram's bunched across 13 to 15; harder and more with each level. **Read as (Julie told, to correct if not):** all of Mrs. Ingram's Academy jobs move, the held vehicle-area ones included; all of Ms. Tran's; Mr. Quinn's and Ms. Young's split like the others; decision 5's four Motor Row washes go with them. Level 11 then plans about 70 jobs (22 live) against the earlier target of about 177. **Proposed (Gameplay):** the bunches, how each grows by level, pay by the framework; built when Levels 13 to 15 open.

**Julie's answers on closed work areas, the Academy's hours and the work-vehicle route (2026-12-21).** Julie, verbatim: "if the player is driving a bike or vehicle the yellow dots should stop them right before the sign gets put up. they cant go any farther. the academy is 0700-1500. route of stops. didnt you say we had 6 parked vehcles? also you can include the box truck and 18 wheelers. probab;y level 14 and 15 too"; then, on T&L's hourly proposal: "yes i liek this * Open :00–:40 each hour for driving courses. * Closed :40–:00 for grounds work: the yard, car park, warehouse and pines." **Confirmed:** (1) a taped work area has a barrier that stops a ridden bike or a driven vehicle at the sign (people on foot pass); (2) the Academy's hours on the Running Clubs' shared clock: courses :00–:40 each hour, grounds work :40–:00 (this replaces 07:00–15:00); (3) the Levels 14–15 work-vehicle contract is a route of stops and includes the box truck and the 18-wheelers. **Read as (Julie told, to correct if not):** the hours begin with the courses, the Academy's grounds jobs offered at any time until then; the big rigs at Levels 14 and 15. **Proposed (T&L, Gameplay):** the barrier round the job's own area so it never closes a through road, the area empty before it goes up, Junction's pickup window kept open.

**Julie: the work vehicles wait for Levels 14 and 15 (2026-12-21).** Julie, verbatim: "i would save the work vehicles for level 14 or 15 or both. add more cars like 5 level 14 and 6 level 15". **Confirmed:** the Auto Spa's contract cleaning of the work vans, trucks and pickup is Level 14 and 15 work, not Level 11 or 12; 5 vehicles a job at Level 14 and 6 at Level 15 (past her earlier cap of 5, for these jobs). **Read as (Julie told, to correct if not):** both levels. **Proposed (Gameplay):** which vehicles and businesses, one site or a route, whether more parked work vehicles are needed; pay by the framework; built when those levels open (the cap is 12 today). The 6 held work-vehicle jobs leave the Level 11 and 12 lists.

**Julie's directions for the jobs held under the vehicle rule (2026-12-21).** Julie, verbatim: "the autospa can pay to have the work vehicles cleaned. the academy is not a 24 hr business so we could have the work done in off hours. pressure washing the loading areas could put up yellow tape or a sign that says workers present and no trucks can make deliveries while someone is working. this is how businesses do it." **Confirmed:** (1) the work vans, trucks and pickup are cleaned as the Auto Spa's paid contract work (Mr. Delgado as customer); (2) the Academy's vehicle-area jobs are done outside its opening hours; (3) a loading area being worked is closed with tape or a "Workers present" sign and no truck delivers there until the job ends. **Proposed, to come back to Julie (Gameplay with T&L):** the job books its zones for its whole length and shows the tape and sign; what a ridden bike or a tester's pickup does at a taped area; the Academy's hours on the game clock; whether the pause and the long-pause rule are still needed for these jobs. Gameplay revises VEHICLE_SAFETY_RULE.md before building, after checkpoint 2 and the 40-job move.

**Julie's decision: Mrs. Bennett's sweep takes in the records room at Level 13 (2026-12-21).** Julie, verbatim: "mrs bennett hall and lobby sweep could add the record room area to sweep as well level 13". **Confirmed:** from Level 13, the Lobby and Hall Sweep (TownHallSweep) also covers Town Hall's records room. **Proposed detail (Gameplay):** the same job grows by level, like detailing's car count; the bigger area is measured in Studio and paid by the framework; it switches on when Level 13 opens (the cap is 12 today). After the vehicle safety rule in Gameplay's order.

**Julie's decision: 40 jobs move from Level 11 to Level 12 (2026-12-21).** Julie, verbatim: "yes move the 40 jobs to level 12". **Confirmed:** the four Level 12 customers' work (Mrs. Chen, Ms. Parker, Ms. Vasquez, Ms. Moretti) starts at Level 12, reversing A1: their 20 confirmed upkeep jobs, their 15 vehicle-rule jobs (still held) and 5 of the bicycle deliveries (Ms. Moretti's two lunches, Mrs. Chen's uniforms and aprons, Ms. Vasquez's towels). Levels only; pay by the framework. Gameplay confirms the exact list and updates the inventory. **Julie asked why the vehicle safety rule isn't built:** its zones and service are on gameplay/vehicle-safety (65ce263, all zones checked by T&L) but the pause in a running job, the call check and the release checks aren't built, and it wasn't put next in Gameplay's order. It is now next after checkpoint 2 and the move. 45 jobs are held for it (the 40 V and decision 5's five washes): 30 at Level 11 and 15 at Level 12 after the move. **Proposed, Julie decides:** the long-pause rule (after 2 minutes paused, hand the job back with no star lost; Executive Development recommends paying for the work done so far).

**Version 118 saved for Julie's publication (Executive Development, 2026-12-21).** Version 116 plus Gameplay's "Neighbors" achievements group (ec826af) and Residential's re-planned homes to the approved plans (4d3ea93: townhomes 1 to 4, house 1, block A's flats in four rooms), both QA-passed (PRE_SAVE_PASS_NEXT sections 10 and 11). Studio matched main b5dad40 in every script group before the save. Next in Studio: Gameplay's Level 11 checkpoint 2 (12 jobs).

**Julie's decisions (2026-12-21, evening).**
- **Julie, verbatim:** "floor plans are approved". **Confirmed:** the re-planned homes' floor plans (sheets 27, 31, 32: the house's stair at the back off the back hall; the townhome 21.7 x 38, 7 a row, living room ground floor, kitchen first, main bedroom second; the flats' four rooms). **Read as approved with them (Julie told, to correct if not):** the outsides drawn to fit the plans and World's courtyard as shown (20 deep, 6 birches, 4 benches, 4 lamps, two end beds). Residential rebuilds townhomes 1 to 4 and house 1, then the rest; World builds ask A's strip, Linden Court's sidewalks and the courtyard; Interior Design closes the catalog gaps (wardrobe, chest, dresser, a table for four).
- **Julie, verbatim:** "The 3 ideas: car-trunk orders, serving at an event, and Star Laundry's collection route approved". **Confirmed:** three more Level 12 jobs, so 7 approved and not built (with decision 6's produce, parcel and linen rounds and the event tear-down). Gameplay designs them after checkpoint 2; pay by the framework.
- **Julie, verbatim:** "lets get the next 12 jobs finished for level 11". **Confirmed:** Wave A checkpoint 2 (the 10, Mr. Ortiz's windows and Junction's south windows) is built next, priced by the approved framework, through QA and a save.

**The re-planned homes, put to Julie for approval (Executive Development, 2026-12-21).** Residential's set (captures/residential-12ac/, overview 53; plans 27, 31, 32), furnished on Interior Design's checked spots, with World's courtyard (sheet 35, 20 deep). **Proposed, Julie decides:** the house's four rooms with the stair at the back off the back hall and a 5-wide walk from the front door; the flats' outsides unchanged, Bedroom 2 becoming the living room's dining end; the townhome 21.7 x 38, 7 a row, living room on the ground floor, kitchen on the first, main bedroom on the second (or kitchen and living room swapped); the courtyard 20 deep with its 6 birches, 4 benches, 4 lamps and two end beds. Not yet in the catalog: a wardrobe, chest or dresser; the dining table seats two.

**The run clubs and the homes' lights and blinds, saved as version 116 for Julie's publication (Executive Development, 2026-12-21). Julie published version 116 to Grind Line Test (2026-12-21), with version 115's changes in it.** Gameplay's 12ad (Maplewood's 4 routes, the Westbridge Running Club's 5 at :30), Interior Design's 12ae and Residential's 12ac (inside a home the blinds go up and the room lights come on for that player only; the flats lit, the house's blinds with cassettes), with version 115's changes. QA passed all three, all nine routes run to the finish. Next: Gameplay's achievements group rename ('Neighbors'); the re-planned homes' pictures for Julie.

**Julie's decisions: deeper townhomes, and the run clubs (2026-12-21).**
- **Julie, verbatim:** "Make them deeper" (asked: keep the townhomes' 19 x 32 with four rooms inside, recommended; or about 6.5 deeper, 7 a row, the courtyard about 19 deep instead of 32). **Confirmed:** the townhome is re-planned about 21.7 wide and about 38.5 deep (37.5 with the bedroom turned), 7 a row, 14 townhomes, 33 homes in all; the depth comes from the front gardens and the courtyard. **Proposed, for her approval from pictures:** the new townhome and house outsides and plans, and World's courtyard at the new depth (World: the walk and benches fit, six trees would be crowded).
- **Julie, verbatim:** "also the run club is approved". **Confirmed (read as Gameplay's 12ad proposal as drafted, its first option or recommendation on each point; Julie told so):** Maplewood's 4 routes (today's included) and the Westbridge Running Club's 5, every route 2:00 or less; rewards at today's rate per minute of running (Maplewood 55 to 110 Fitness XP and 14 to 28 player XP a run, a short run paying less than today's 100 and 25); the Westbridge club every hour at :30 from the club plaza by the running arch, opening at Level 11, no pacers yet; Westbridge runs count toward the Running Club achievements (First Steps reads "Finish your first Running Club run."). Gameplay builds it; Julie publishes once it is in (with version 115's changes).

**Correction to the townhome re-plan (Residential, 2026-12-21): the townhome question goes back to Julie.**
- **What was wrong:** Julie's "Re-plan them" was asked with the townhome "about 1.2 wider and 1.4 deeper". Residential found the stair's U takes about 9 of the depth on every floor in the same place, so the floor holding the bedroom and the bathroom needs about 36.5 inside: the roomy townhome is about 6.5 deeper at 7 a row (21.7 wide, the rows' length unchanged), 7.5 at 8 a row. The north row's back is against Market Street, so the depth comes out of the front gardens and the courtyard between the rows: about 13 of its 32. World: 8 a row at 20.2 wide can't fit without moving apartment block A or a road.
- **Unchanged:** the detached house's re-plan (inside its 32 x 26, new window places), the flats keeping their outsides, and the lights and blinds.
- **Asked again (proposed, Julie decides):** the townhomes keep today's 19 x 32 and outside with the four rooms inside (Interior Design's today's-outsides layout: living room at the front of the ground floor, kitchen behind with dining for two, master bedroom upstairs at the front, bathroom upstairs at the back; the walk survey found no tight route; 16 townhomes) — recommended by Residential and Executive Development; or the deeper townhomes (7 a row, 14 townhomes, the courtyard about 19 deep instead of 32).

**Julie's decision on the homes inside (2026-12-21).**
- **Julie, verbatim:** "Re-plan them" (asked: keep today's outsides, or re-plan the townhome and the detached house for roomy rooms; both options carried the lights and blinds, recommended).
- **Confirmed:** the townhome (TH-1) and the detached house (SH-1) are re-planned so a master bedroom, living room, bathroom and kitchen are each at Interior Design's roomy sizes (the house gets new window places; the townhome about 1.2 wider and 1.4 deeper); the flats keep their outsides with the four rooms inside; a ceiling light in each room and the blinds raised, only on the screen of the player inside, no shadows.
- **Still to approve from pictures:** the new outsides, the plans and the views inside, and the townhome count (8 a row if World can lengthen the rows, else 7: 33 homes). Townhomes 1 to 4 and house 1 are rebuilt after that approval; the other 12 townhomes and 8 houses wait for it.
- **Who:** Residential (the plans and the light fixtures), Interior Design (the standard, the switching code, the furniture), World (the rows' length).

**The homes inside: Executive Development's request to Julie (2026-12-21, Residential's 12ac with Interior Design).**
- **Found:** no home has a light inside and every blind is drawn (Studio's Edit view hides this). Four rooms at Interior Design's roomy sizes do not fit in any home type inside today's outsides: the townhome is 17 wide inside with its stair band, the detached house's windows are spaced for rooms about 11 wide, the flat's front door is fixed by its stair core. The walk survey found no tight route in the townhome or the flats: the dark made them feel tight. Built so far: townhomes 1 to 4, apartment block A, detached house 1.
- **Asked (proposed, Julie decides):** 1. the lights and blinds: a ceiling light in each room and the blinds raised, only on the screen of the player inside (passers-by see them drawn; at most 16 lights, none casting shadows). Recommended. 2. the room size: A, keep today's outsides, the four rooms take today's shapes joined up, the small ones with lighter furniture; or B, re-plan the townhome and the detached house (new window places; the townhomes about 1.2 wider and 1.4 deeper, so 7 a row instead of 8 unless World finds the length), the flats as A. Recommended: B, since only 6 homes are built and room to move is the goal.

**The shaded grass and the wallpapers in Phone Studio, saved as version 115 for Julie's publication (Executive Development, 2026-12-21).** Gameplay's 12ab2 (the park's shaded grass reads green) and UI/UX's 12q4 (Wallpapers in Shopping › Phone Studio from Level 2, faster icon packs). QA passed both. Next in Studio: Gameplay's run club routes (12ad).

**Run club routes, and a Westbridge run club (Gameplay, slot 12ad, 2026-12-21).**
- **Julie, verbatim:** "who is handling the run club? The maplewood run club needs 3 to 4 different routes possibly lengths and times for runs as well. also i would like to add the run club to westbridge and i would like it to be once an hour but at maplewoods 30 min mark . same thing atleast 5 different roytes with diffent lengths and times."
- **Confirmed:** the Maplewood Running Club gets 3 to 4 routes (different lengths and times wanted), still on the hour; a Westbridge run club runs once an hour at :30, with at least 5 routes of different lengths and times. Gameplay owns the run club (Milestone 5A).
- **Proposed, for Julie's approval where it changes rewards or levels:** the route chosen from the run's key and rotated, shown in the Community app and the reminder; routes on paths, sidewalks and crosswalks (T&L consulted on road crossings), each finishable by a new player; rewards scaled to each route's measured time at today's rate (100 Fitness XP and 25 player XP for about 2 minutes); Westbridge's meeting point, opening level, name and achievements. Route maps and a table to Julie in one request.

**Maplewood Park's shaded grass back to normal (Gameplay, slot 12ab2, 2026-12-21).**
- **Julie, verbatim, to Gameplay:** "i think the shaded grass should go back to normal"; then, shown the before and after pictures: "Yes, use it". **Confirmed:** the uncut grass under a tree's canopy gets a shade look (lit slightly from within, saved in the place as ServerStorage.PropLooks.GrassTuftShade) so it reads green in shade, not black. The rest of the lawn, Lighting, shadows, trees, pay, XP and spots are unchanged.
- **Next:** Gameplay lands branch gameplay/shaded-grass (a20cba1) on main and syncs it after UI/UX's 12q4; QA checks both; then the next save.

**Julie's decision on wallpapers and icon packs (given to UI/UX & Phone, 2026-12-21).**
- **Julie, verbatim:** "yes build it and start wallpaper at level 2 so we can get rid of the app and move it all over to shopping" (after her pictures of the plain Wallpapers icon and the slow icon packs).
- **Confirmed:** faster icon-pack loading; Wallpapers unlocks at Level 2 (was Level 1, the same as Shopping); the Wallpapers app comes off the home screen and all of wallpapers moves into Shopping › Phone Studio (P12.2's plan).
- **Accepted by Executive Development (UI/UX's details, within her decision):** Phone Studio's Wallpapers tab comes first and it opens there each time Shopping opens; ringtones stay hidden (not built); pack icons fetched in the background 8 s after joining, 6 at a time, the pack in use first. Saves, purchases and Robux receipts unchanged, no save migration; before Level 2 everyone keeps their wallpaper or the default.
- **Next:** UI/UX's Studio turn (12q4) after Residential's 12ac, T&L's review of the PhoneController lines, QA, then the next save.

**The whole Town Hall lawn, saved as version 113 for Julie's publication (Executive Development, 2026-12-21). Julie published version 113 to Grind Line Test (2026-12-21).** Gameplay's 12ab: Mrs. Bennett's lawn mows as one whole lawn, no bare lanes beside the trees, at the same $440 and 275 XP. QA passed it. Next: Residential's proposal for the homes (12ac).

**Julie inside the homes on version 111 (2026-12-21).** The test entry works live for her tester account.
- **Julie, verbatim:** "the homes are pretty dark inside and one thing i noticed is it is hard to get around inside especially the detached house because the stairs are ight in front of the door"
- **Confirmed (her report):** the homes are too dark inside; they are hard to get around, worst in the detached house, whose stairs are right in front of the front door.
- **Found (Executive Development, from the files):** the homes have no lights inside (Maplewood's homes have a ceiling light in their rooms), and every window's blind is drawn for everyone, the person inside included. In the detached house the stair's foot starts 3.6 inside the front door and faces half the doorway.
- **Proposed, needs Julie's approval from pictures (Residential with Interior Design, slot 12ac):** lights in each room and the blinds open for whoever is inside; a detached-house layout whose front door opens into a clear hall; a check of the townhome's and the apartments' routes. No Lighting, graphics quality or shadow changes.
- **Julie, verbatim (same day, comparing a popular Roblox game):** "the rooms you enter are big so you have room to manuever". **Confirmed:** the homes' rooms should be big enough to move around in comfortably. **Proposed, needs her approval from pictures (Residential with Interior Design, 12ac):** A, open up the plans inside today's footprints; or B, bigger homes (lots, street, the 35 approved homes and phone cost stated). The general principle only, no other game's layouts or look. The other 12 townhomes wait for her choice.
- **Julie, verbatim (same day):** "they do not need so many rooms. maybe a master bedroom, living room, bathroom kitchen". **Confirmed:** the homes need fewer rooms; her suggested set is a master bedroom, a living room, a bathroom and a kitchen. **Proposed, needs her approval from pictures (Residential with Interior Design, 12ac):** each home type she can enter gets those four rooms, each at least Interior Design's roomy size (proposal c4eac1b: living room 18.5 x 16.5, master bedroom 15.5 x 15.5, kitchen with dining 12 x 16, bathroom 10 x 10, halls 5 wide), inside today's footprints and approved outsides, the stair off the front door; bigger homes only as the fallback.
- **Interior Design's answer (proposal, commit 9289b50):** the blinds open and the ceiling lights switch on only on the screen of the player inside the home; passers-by still see the blinds closed; one plain warm ceiling light a room, none casting shadows.
- **Maplewood Park's dark grass (Gameplay, 12ab):** the uncut grass in the big maple's full shade has always rendered near black (Lighting, the grass mesh and the trees are unchanged); it stood out because the shaded grass was the last left. Options for Julie: leave it, or lighter grass under the trees (pictures first).

**The test entry for Julie's tester account and Maplewood's grass in Westbridge, saved as version 111 for Julie's publication (Executive Development, 2026-12-21). Julie published version 111 to Grind Line Test (2026-12-21).**
- **The test entry:** Julie's phone account isn't the game's owner, so the owner-only entry stayed off for her ("No button at all"). It's on the testers' list she approved, so the entry now switches on for the owner or a listed tester, on Grind Line Test only (Residential, 12z and 12z2; Executive Development's decision). The detached house's front door is added.
- **The grass:** every Westbridge lawn is Maplewood's plain grass, and the three bright unfinished lawns at Linden Court and the corner park match (World, 12aa).
- **QA passed both.** Next: Gameplay's whole Town Hall lawn and Maplewood Park's dark grass (12ab).

**Julie's live check of version 109 (2026-12-21): the test entry and Westbridge's grass.**
- **Julie, verbatim:** "i cant get into the townhome, the house or the apts. why is the grass differnt in westbridge? it should be the same as maplewood"
- **Confirmed (Julie):** Westbridge's grass is the same as Maplewood's. Maplewood's lawns are plain Grass, colour 527a36; its ground plain Grass 608a42, which Westbridge's ground already matches.
- **Proposed implementation (World, slot 12aa):** WB.luau's lawn becomes Maplewood's lawn (it was the tinted GL_Lawn variant), every Westbridge lawn is changed in place, and the three bright greybox lawns still showing (the townhome and apartment courtyards at Linden Court, the corner park) take the same colour. Nothing else in the landscaping changes.
- **Julie's mowing pictures (same day):** the Town Hall lawn mowed in strips (its mowing area was built as three strips with gaps along the two lines of trees) and Maplewood Park's uncut grass looking black under a tree. Gameplay (slot 12ab): the whole Town Hall lawn as one area; the park's cause to find, with no lighting, shadow or tree changes.
- **Julie, verbatim, on the Town Hall lawn's pay with the whole lawn:** "keep the rate the same". **Confirmed (as Executive Development read it and told her):** its pay and XP stay at $440 and 275 XP.
- **The test entry (Residential, slot 12z):** it passed in Studio but not on the live server. Residential makes the owner check wait for the game to load and retry, and adds the detached house's front door; QA checks it before the save.

**The Fleet Detail fix and Mr. Ellis's yard cars, saved as version 109 for Julie's publication (Executive Development, 2026-12-21). Julie published version 109 to Grind Line Test (2026-12-21), with versions 107 and 108 in it.** Version 109 is version 108 plus:
- **The Fleet Detail** (Mr. Turner, Commercial Motors): no vehicle is more than an SUV's work, 59 spots a step instead of 107–109; pay and XP unchanged (Gameplay, 97e1a35).
- **Mr. Ellis's Service Detail rings:** Auto Service's three yard cars stand 2 further from the fence, so there's room to work round them; the WAITING / READY words moved 1 to stay clear (Executive Development, d310a98 and e98e2a5).
- **QA passed both in one Play** (SECTION9_AUDIT_2026-12-20.md section 17).
- **Animal Care's focus share (Executive Development's call, 2026-12-21):** with the repeat rules, an Animal Care focus brings about 44% of calls instead of 50%, for variety. Julie's section 3 asked for fewer repeats, so no question to her; it's a note in her playtest response.

**Gameplay's playtest fixes and the Motor Row detailing jobs, saved as version 108 for Julie's publication (Executive Development, 2026-12-21).** Version 108 is version 107 plus Gameplay's 12u + 12v (main 476da3a).
- **In it:** a customer's repeat calls are limited by the clock as well as by count (section 3); targets rotate (Mrs. Foster's places, groups of window panes, the details' cars); the rarely offered pressure washes ring (section 9); no litter under vehicles (section 4); the detailing jobs: the five Motor Row managers' own details and Mr. Delgado's contract details, 2 cars at Level 11 and 3 at Level 12, pay and XP from the approved framework.
- **QA passed it** (SECTION9_AUDIT_2026-12-20.md sections 11 to 13).
- **Known, to follow:** the Fleet Detail is about twice the work of the other 3-car details (Gameplay's fix in Studio next, 12x); Mr. Ellis's Service Detail doesn't ring until the Auto Service yard cars have room.
- **Before Level 13 opens:** the Spa and Collision & Recovery have 3 cars with room, and Commercial Motors 4, so 4 and 5 car details need cars from a second spot, as Julie allowed ("2 here and 3 there").

**The Level 11 and 12 playtest fixes so far, saved as version 107 for Julie's publication (Executive Development, 2026-12-21).**
- **In it:** Harvest Foods' strip leaves no longer land in the front beds; the signs whose posts showed across their faces (T&L and World); the driving call strip's long job names on two lines; the job card's titles wrapping instead of being cut off; the Icon packs section in Shopping › Phone Studio with the 10 newer packs; the detached house at Willow Crescent; the owner-only test entry to townhome 1 and flat A2 (on the pre-launch removal list).
- **QA passed every piece** before the save, on the iPhone 7 and the iPhone 17 Pro (docs/gameplay/PRE_SAVE_PASS_NEXT.md). Studio = main be389a1.
- **Still to come from the playtest:** the repeat fix, rotating targets and the never-offered washes, the litter rule (Gameplay 12u); the detailing jobs (12v); sections 6–8 (12w).

**Icon packs: Julie confirmed the 10 new packs' prices (2026-12-20, sent by her to UI/UX & Phone).**
- **Her table, verbatim:** Holo Wave, Robux, 10 · Comic Rush, Free · Emerald Empire, Robux, 20 · Arctic Frost, game cash, $400 · Matcha Mood, Free · Heavy Duty, game cash, $500 · Heritage Club, Robux, 15 · Sunset Boulevard, game cash, $300 · Moonlight Club, Robux, 10 · Blueprint, game cash, $500. The same as her first list in [ICON_PACKS.md](../gameplay/ICON_PACKS.md).
- **Next (UI/UX & Phone):** upload the 110 icons (11 a pack, no gears) in a Studio turn, then the 10 packs in Config/IconPacks with tests. The free and cash packs work once the shop screen exists; the 4 Robux packs show "coming soon".
- **Creating developer products for the 4 new Robux packs** (Holo Wave, Moonlight Club, Heritage Club, Emerald Empire): Julie, asked, said **"Not yet"** (2026-12-20). They show "coming soon" until she approves them.
- **The Shopping page: Julie confirmed (2026-12-20):** "you can add the icon packs to the shopping page but i thought you were asking about trying to add robux to them and create IDs for them". So every pack goes into Shopping › Phone Studio's Icon packs section (ICON_PACKS.md); her "Not yet" covers only the Robux products and their ids. Free and cash packs work there; Robux packs show their price and "coming soon" until their products exist. UI/UX & Phone.
  - **Built** (UI/UX & Phone, branch phone/phone-studio-packs, 391 tests): a Phone Studio chip in today's Shopping, the packs list and pages, Use, a one-tap cash Buy, and "Coming soon" for every Robux pack. Its layout choices are UI/UX & Phone's, within her approval.
  - **The unlock level: Julie, 2026-12-20, "Level 2 is fine".** Her earlier record says all packs are available from Level 1; until the Shopping redesign moves Shopping to Level 1, the packs open with Shopping at Level 2.
- **The first five products:** UI/UX & Phone could make them from a second Studio window. Julie chose to wait until she knows which experience is published; it's on section 12's pre-launch checklist.

**Westbridge homes: Julie's Executive Approvals (2026-12-20), all five decisions answered.**
- **Her words, verbatim:** [APPROVALS_2026-12-20_RESIDENTIAL.md](APPROVALS_2026-12-20_RESIDENTIAL.md) (given to Residential directly).
- **Approved:** the joined row of four townhomes and the rebuilt apartments (visual approval complete); the plain tinted brick for townhomes (apartments keep their red brick); the 19 × 32 townhome; the detached house at 32 × 26; detached homes 5–7 moved forward.
- **Before the other 12 townhomes:** mobile performance testing, accessibility testing (backpacks, layered clothing, a physical phone, stair and small-room cameras, furnished rooms, two players and visitors) and a lighter window-box phlox and catmint, with today's flowers as the quality reference. The heavier flowers aren't copied to all 16 meanwhile. Then the 12 follow without another design approval.
- **In parallel now:** Residential, the detached house prototype; World, the window-box flowers; QA with Residential, the phone and accessibility tests; Interior Design, furniture placement that keeps the approved routes; Executive Development, Studio access, integration, the roadmap and publication. Measure residential performance as buildings are added, not one prototype at a time.
- **She asks to hear back only** about significant design changes, failed tests or real blockers.

**Automotive Care: more jobs at the car businesses (Julie's decision, 2026-12-20).**
- **Why:** QA's simulation (b7fc375): at Level 12 the only Automotive Care work that can ring is Mr. Delgado's Exterior Detail, so once Automotive Care is set (Julie set it halfway through her Level 12 play) every Automotive Care call is his: 3 or more in 10 minutes in 91% of sittings. QA offered two options: limit his repeats (which lowers the skill's share) or let Maplewood's car washes ring.
- **Her decision, verbatim:** "ok so that just means we need different jobs for automotive care. there are alot of car companies im sure we can fit it quick." Neither of QA's options; new Automotive Care jobs instead.
- **Proposed implementation (Gameplay builds, Executive Development provides Motor Row's cars; within the approved pay and XP framework, so no per-job approval):**
  - one detailing job at each car business, offered by its approved manager, each rotating through that business's own vehicles: Economy Motors (Ms. Young, the lot), Premier Automotive (Mr. Quinn, the cars on show), Westbridge Auto Service (Mr. Ellis, serviced cars), Motor Row Collision & Recovery (Ms. Jensen, repaired cars), Westbridge Commercial Motors (Mr. Turner, its vans and trucks), and Precision Auto Spa's Exterior Detail rotating through all its vehicles;
  - Level 11, so they ring at Levels 11 and 12; times measured in game time; any job outside the framework comes back to Julie as one list;
  - with the repeat fix, so Mr. Delgado no longer repeats and Automotive Care keeps its share. QA re-runs its Automotive Care profile on the result.
- **How many cars: Julie's decision (2026-12-20), verbatim:** "also this job pays very very well for just cleaning 1 car. they should really be cleaning about 3 to 4 cars so we can make this a level thing 2 cars lower pay lower xp level 11, 3 cars level 12, 4 cars level 13 and so on probably cap at 5 cars".
  - **Confirmed:** a detailing job cleans 2 cars at Level 11, 3 at Level 12, 4 at Level 13 and 5 from Level 14 on (the cap). Fewer cars, lower pay and XP. This replaces Exterior Detail's $315 for one car.
  - **Proposed implementation:** the car count follows the player's level when the call rings; pay and XP come from the framework on each count's measured game time (a new player's and an experienced player's); Levels 13 and 14 take effect when those levels open. It applies to the Westbridge detailing jobs (Level 11 and up); Maplewood's Level 2 car wash is unchanged. Gameplay; QA checks each count.
  - **Julie, 2026-12-20, verbatim:** "maplewood stays the same. each place does not have to have 5 cars in it. it could be 2 here and 3 there." **Confirmed:** Maplewood's car wash is unchanged, and a job's cars don't all have to stand in one place: a 5-car job can be 2 cars in one spot and 3 in another, so no lot needs 5 cars and none are added for it.
  - **Cars at another business: Julie, 2026-12-20, verbatim:** "it could be the auto spas job they were hired by the companies". **Confirmed:** a job whose cars are at other companies' lots can be Precision Auto Spa's (Mr. Delgado's), the Spa hired by those companies. **Proposed:** each manager's own-lot detailing stays as planned; Mr. Delgado also offers contract details across the companies, kept apart by the repeat rule so he doesn't take most Automotive Care calls.

**Julie's Level 11 and 12 live playtest (2026-12-20): variety, repeats, reachable work, signs.**
- **Her report, verbatim:** [PLAYTEST_2026-12-20_LEVEL_11_12_LIVE.md](PLAYTEST_2026-12-20_LEVEL_11_12_LIVE.md). She reached Level 11, then Level 12 MAX, through play.
- **Her points:**
  - Level 11 calls mostly Maplewood (section 2; the figures match her version 94 report);
  - Mr. Delgado three times in about 10 minutes, always the same car (3);
  - Sawyer's litter under a parked vehicle (4);
  - sign supports across the sign faces, district-wide (5);
  - pressure washes finish early: establish new-player and experienced-player times before changing anything (6);
  - truncated text in the job panel on phones, and navigation checks (7);
  - XP still shown at Level 12 MAX (8);
  - a full job-system audit with simulations, compared with what she saw (9).
- **Her rules (11):** causes first; no duplicate jobs, no removing Maplewood, no arbitrary payout changes, nothing harder without evidence; fix the underlying problem everywhere. One response: root causes, systems and files, fixes, validation, verified in Studio versus needs her playtest.
- **Owners:** Gameplay (2, 3, 6, 7 navigation, 8, 9), QA (9's simulations and every check), World (4, 5 and the sign list), T&L and Executive Development (their own signs), UI/UX & Phone (7's text). In the group notes: playtest-2026-12-20-response-assignments.md.
- **Known already:** 16 Westbridge jobs are built at Level 11 and 9 at Level 12; the about 180 is her directive's target, mostly planned, not built.

**Job times: Julie's decision (2026-12-20).**
- **What she found** (version 105): "everyone of the leaf blowing jobs i have finished before the timer in westbridge".
- **What Gameplay measured** (game time, arrival to reward; gameplay-job-times-2026-12-20.md in the group notes):
  - the five Westbridge leaf jobs take 20–50 s against 75–240 s on their calls (Frontage 40 s of 150, Harvest strip 32 of 150, Sawyer 50 of 240, Junction 20 of 75, Town Hall 44 of 75);
  - per real minute they pay 1.7–4.8 times the framework's $125, with XP high by the same factor;
  - most other Westbridge jobs and Maplewood's LeafBlowing (34 s of 90) are short too;
  - the cause: slot 12h scaled each job to a reference job's approved time, and those approved times were never timed in seconds.
- **Confirmed by Julie:** "Yes, add work": jobs that finish too early keep her approved pay and XP and get more real work, so each takes the time on its call.
- **Implementation (Gameplay's proposal, as put to her):**
  - new work from existing mechanics: bag the leaf piles, carry the bags to the property's bin, and more ground on the same property (World);
  - every job measured again in game time once its work is built;
  - a job that still can't reach its call time comes back to her with pay and XP at its measured time, as an exception.
- **Next:** Gameplay times every other job (Maplewood's, the deliveries, EventSetup) and drafts the work plan; World fixed the 7 Harvest strip leaves that couldn't be cleared (main d519deb).

**The Career screen's next-steps fix, saved as version 105 for Julie's publication (Executive Development, 2026-12-20). Julie published version 105 to Grind Line Test (2026-12-20).**
- **What:** Skills → Career → Your next steps suggests only jobs open at the player's level (Gameplay, 33b72bc). At Level 10 it named a Level 11 Westbridge job; now it names Garden Cleanup. QA passed it at Levels 1, 5, 10, 11 and 12.
- **Julie's own checks so far:** her level after the XP table change passes (Level 11 before, jobs since, now Level 12). A save across a rejoin and job times are still open.
- **Julie is the only player on Grind Line Test** (2026-12-20), so test builds need no server shutdown.

**The phone's Level 11–30 support, saved as version 103 for Julie's publication (Executive Development, 2026-12-20). Julie published version 103 to Grind Line Test (2026-12-20).**
- **Julie's yes to the merge:** "Yes, merge it" (2026-12-20). The second UI/UX & Phone session's Garage, Skills, Home and Messages work is on main as 304a10d; 388 tests pass.
- **QA:** review and Play pass both passed. Levels 1–10 read as before, apart from the bike's "Get off" and Home's district on the Properties card. Future vehicles and homes show only "🔒 Level N", and none is announced yet.
- **Found, already live, for the next build:** Skills suggests a Westbridge job to a Level 10 player (Gameplay).
- **Next:** Gameplay's Skills fix for the next build. Julie's own checks on Grind Line Test: her level after the XP table change, a save across a rejoin, and job times.

**The fix build, saved as version 101 for Julie's publication (Executive Development, 2026-12-20). Julie published version 101 to Grind Line Test (2026-12-20).**
- **The problem on the published build (version 100):** Mr. Delgado's Exterior Detail at Precision Auto Spa had nothing to clean and paid in full after 30 seconds. The Spa's library car couldn't be hit by the job's rays (World found it; QA confirmed the effect from the code).
- **The fix (Gameplay, 486c15f):** the car's body takes the rays only while the spots are laid out.
- **QA's check: pass.** 60 spots on arrival; nothing finishes without washing; a real wash paid $315 + $32 at 96%; the cars are put back; Maplewood's car wash is unchanged.
- **Not in it:** the phone's Level 11–30 work (the second UI/UX & Phone session), tested in Studio and set back until QA has checked it and Julie says yes to merging it.
- **Next:** QA checks the phone's Level 11–30 work, then it goes to Julie for her yes to the merge. Her own checks on Grind Line Test: her level after the XP table change, a save across a rejoin, and job times.

**Checkpoint 1's build: published by Julie to Grind Line Test, with all servers shut down (2026-12-20).**
- **In it:**
  - checkpoint 1's 8 Westbridge jobs at her figures, ringing through real calls;
  - the framework's XP on the 17 playable jobs, the call rotation and the 3-in-10 customer limit;
  - UI/UX & Phone's step 1 (call history with All and Missed, Call back, the notice fix) and the icon packs' save field;
  - her XP curve from Level 7, with the move that keeps every player's level (Gameplay, 12o), and QA's R11 balance fix;
  - Sawyer's shorter counter and brighter store (World, 12i) and Residential's first townhomes and apartment block A (12g).
- **Checked:** QA's combined pass on version 99, and each later turn by its department in Studio. The last three were in Studio when she published, so they went in with it.
- **Before it:** Studio froze in a long Play (about 9 GB). Julie restarted it at version 97, and each department put its work back from git and checked it.
- **For the next build:** the detailing cars give the job no spots to clean (World's finding; Gameplay fixes it).
- **Next:** QA's checks on Grind Line Test (the curve's move on a real join, a save across a rejoin), UI/UX & Phone's second session (12k), and her playtest.

**Pay, XP and checkpoint 1: Julie's approvals (2026-12-20).**
- **Her words, verbatim:** [APPROVALS_2026-12-20_PAY_XP_CHECKPOINT1.md](APPROVALS_2026-12-20_PAY_XP_CHECKPOINT1.md).
- **The pay and XP framework is approved:** $125 a measured minute, 70 XP a minute with 25 s for the call, +10% a factor up to +30%, and Westbridge at least 10% ahead of Maplewood's best.
  - The 17 playable jobs get the new XP.
  - Jobs that follow the framework need no approval; only big exceptions go to her.
  - Gameplay also monitors the cash economy.
- **Level 11 → 12 stays at 3,000 XP.** No threshold goes up without her. Players keep their levels and progress.
- **Partial XP after a two-minute vehicle block is approved,** with her conditions and the hourly limit for now. It's monitored, and server-checked tracking is reviewed as a replacement.
- **The five Robux icon pack products are approved.** Purchases stay disabled until purchase testing is approved. Ten more packs come later.
- **Checkpoint 1's 8 jobs are approved at $2,155 and 1,435 XP in all.** Next: QA, call reachability and vehicle safety, then a saved build for her to publish.

**The Level 11–12 expansion: Julie's directive (2026-12-20).**
- **Her words, verbatim:** [DIRECTIVE_2026-12-20_LEVEL_11_12_EXPANSION.md](DIRECTIVE_2026-12-20_LEVEL_11_12_EXPANSION.md). It answers [APPROVAL_REQUEST_2026-12-20.md](APPROVAL_REQUEST_2026-12-20.md).
- **Decided:**
  - Ms. Moretti, Mrs. Chen, Ms. Vasquez and Ms. Parker move to Level 11 for maintenance.
  - The Enterprise Center's grounds are deferred.
  - Sawyer's counter is shortened, and the store gets more light.
  - The long pause is approved, with her safeguards. Partial XP is reviewed separately.
  - The five Motor Row washes are held.
  - The 4 Level 12 jobs and Mrs. Bennett's wording fix are approved.
  - The Town Hall and Spa window jobs are approved.
  - The icon packs' save field is approved.
- **New work:**
  - the XP curve rises from Level 7 (250, 500, 750, 1,500, 3,000), with no demotion;
  - one pay and XP framework from measured play;
  - 15 Level 11 bicycle deliveries and 15 Level 12 courier rounds;
  - 32 Level 12 operations jobs;
  - a large call-variety simulation.
- **Her targets:** about 177 Level 11 and 60 Level 12 jobs, after duplicates are removed.
- **Her new standing rules:**
  - minor grammar fixes don't need her approval;
  - jobs priced by the approved framework go in without asking her; only exceptions come to her;
  - no travel allowance or new-customer bonus.
- **Who does what:**
  - Gameplay leads the inventory and the report;
  - World does Sawyer's store and the property review;
  - T&L does vehicle safety and the bicycle routes;
  - QA does the call simulation, the XP move and the job tests;
  - UI/UX & Phone does the icon packs.
- **Studio order:** 12a, then Gameplay's checkpoint 1 timing (12h), then QA's pass of all 25 jobs (12j), then Residential (12g), then Sawyer's store (12i).
- **Found:** levels are worked out from total XP (`Levels.ofData`), so the new curve as written would move a Level 11 player back to Level 10. Gameplay designs the move that keeps each player's level before anything changes.

**The phone redesign: approved, now UI/UX & Phone's main work (Julie, 2026-12-20).**
- **Her words:** "we have already approved the new phone look what is left to approve to get it fixed?"
- **Taken as approving every open redesign decision:** 6, 11 (option A), 12, 13 and 14. Where a decision has a sub-choice, UI/UX & Phone uses its own recommendation and reports it. The IconPacks save field stays a separate decision, because it changes the save.
- **The order:** after the icon uploads, finish step 1 (with call history), then step 2 (the home screen and icons, the first step she sees), then steps 3–5. Each step is built whole on disk and goes into Studio in one turn, not piece by piece.
- **The remaining size, confirmed by UI/UX & Phone (2026-12-20):**
  - about 5–6 sessions until step 2 is in her hands (the rest of step 1, about 2, then step 2, 3–4);
  - about 14–18 for the whole redesign:
    - step 3: 4.25–5.25;
    - steps 4 and 5: 1–1.5 each;
    - device tests: 1.5–2;
    - integration: 1.5–2.
  - The icon packs add 1–1.5.
- **A second phone session** is proposed for the Level 11–30 support in Garage, Skills, Home and Messages, each in its own file. Maps, the call card, Contacts and Inventory live inside PhoneController, so they stay with the main session.
- **The icon uploads (12a) are done.** Julie fixed the folder setting. All 13 packs are up: 143 icons, every one approved by moderation; the gears weren't uploaded. The ids are in docs/gameplay/ICON_PACKS.md.
- **Decided by Julie (2026-12-20):**
  - Champagne Society becomes **Rose Gold Society**, with the same artwork and 15 Robux. Roblox's filter hid "Champagne".
  - The 143 icons are correct. The 13 settings gears stay in the creative library for later; nothing more is uploaded.
  - The second phone session is approved and started (local_3bbbcffe-0086-440b-a295-db608d52e424) for Garage, Skills, Home and Messages.
  - Her rules for both phone sessions: the same design standards; shared data coordinated; no conflicting edits to shared phone files; no unapproved prices, unlock levels or mechanics; built with Level 60 in mind, with Levels 1–30 working first; isolated saves for testing; Studio and integration through Executive Development.
  - **No more session-count estimates.** Tested features come to her as they're ready.

**Westbridge homes: Julie's decisions on request H, and a scale review before copying (2026-12-20, given to Residential directly).**
- H1 to H3 are approved with refinements: see [APPROVAL_REQUEST_2026-12-19.md](APPROVAL_REQUEST_2026-12-19.md), section H.
- **The order (Residential):**
  1. the scale and accessibility review on the first build;
  2. the exterior refinements;
  3. a connected row of townhomes 1–4, shown to her before the other 12 are copied;
  4. a revised floor plan, if 19 × 32 doesn't move comfortably.
- **Who else:**
  - World makes the lighter flowers, shared by every district.
  - Interior Design plans the blinds, the patio furniture and the furniture places.
- The small homes still wait for B1 and B2.

**Julie's priority (2026-12-20): expand the playable Level 11 and Level 12 jobs, with playable checkpoints as development proceeds.**
- **Her words:** "Today's primary development priority is expanding the playable Level 11 and Level 12 job inventories so I can continue playtesting while development proceeds." "Do not wait until the entire Level 11–12 inventory is complete before providing playable checkpoints."
- **Also confirmed by her:** "The Wallet rename has been verified throughout the game and is complete."
- **Gameplay leads.** World, T&L and QA give it their parts.
  - **First, Wave A** (27 assignments) in tested checkpoints. Each batch's pay and XP go to her for approval with its build.
  - **In parallel,** one consolidated inventory, docs/gameplay/LEVEL_11_12_JOB_INVENTORY.md. It has her eight fields per job and reconciles, without double-counting:
    - the 17 approved;
    - the 27 Wave A;
    - the 103 (later 151) identified;
    - the 24 (in 35) vehicle-rule jobs;
    - every other audit.
  - It answers her five questions: Level 11's total, Level 12's total, playable now, buildable now, and which need development or approval.
- **The call-distribution fixes:** done and published in version 97; QA is re-checking the saved code.
- **Other departments** continue their approved work in parallel. All safeguards stay.
- **The brief:** level-11-12-job-inventory-brief-2026-12-20.md in the shared notes.

**The Level 11 playtest fixes, saved as version 97 for Julie's publication (Executive Development, 2026-12-20). Julie published version 97 to Grind Line Test (2026-12-20).** Version 96 was a checkpoint before the place switch for the product prices, not for publication.
- **In it:**
  - T&L's driving readout, moved and shortened;
  - Junction's staff entrance and the Commerce Park sidewalk and bike lane (World);
  - the call rules: the 30/70 split, rotation, the customer balance, and Mrs. Bennett's documents run as the first Level 11 call, back as the third call after a decline (Gameplay; QA 18 of 18);
  - the phone fixes: the local clock, numbered badges, Mr. Sawyer's place line, wrapped instructions, the pin label (UI/UX & Phone);
  - the Robux wallpapers at 10 Robux, matching the 27 products Julie allowed to change.
- **Her decisions recorded:** icon pack prices (13 packs, from Level 1), the wallpapers at 10 Robux, and "Yes, call more" for Preferred Work and courses (R11p).
- **Studio = disk** before saving, except the known holds: T&L's DrivingService `rides()`, World's markers and Sawyer's route link (slot 12b).
- **Next:** Julie publishes version 97. Then World's entrance markers (12b), UI/UX & Phone's icon uploads (12a), and Wave A.

**Julie's Level 11 phone playtest (version 94, 2026-12-19, late): too little Westbridge, a Level 11 acceptance issue.**
- **What she found:** about 50 calls, about 41 from Maplewood and 9 from Westbridge. The 9 were only 4 different jobs (Junction's sweep 3, Sawyer's yard cleanup 3, Harvest Foods' windows 2, the Travel Center's wash 1). She expected about 180 Level 11 jobs.
- **Already known from the documents:** only 8 Level 11 Westbridge jobs are built. The 151 new assignments in [WESTBRIDGE_LEVEL11_ASSIGNMENTS.md](../gameplay/WESTBRIDGE_LEVEL11_ASSIGNMENTS.md) are the expansion inventory, and nothing in it is built yet. Gameplay confirms this against the code.
- **Working (her positive findings):** Level 11 reached by normal play, the 3,000 XP bar, Westbridge calls with the new portraits, jobs accepted and completed, cash, XP and stars rising, call history, navigation markers.
- **Assigned (investigate and propose first; nothing changes until she approves):**
  - **Gameplay:** the real catalogue, why Maplewood dominates, why jobs repeat, her 30/70 split and rotation ideas, and the order for building the expansion.
  - **QA:** a simulator on the real selection code, with 1,000+ calls per Level 11 profile and a 50-call session like hers, before and after; then the next phone playtest's requirements.
  - **UI/UX & Phone:** Mr. Sawyer's clipped business name, truncated instructions, repeated customers in call history, and the badge at 14.
  - **T&L:** the overlapping diagnostics are its driving test readout (DriveTestController, "always on for testers", and Julie is on DriveTesters). T&L proposes hiding or moving it, with UI/UX & Phone saying where it can sit.
- **Her 9 screenshots:** captures/level-11-playtest-2026-12-19/ (kept out of git).
- **Her limits:** no changes to XP, pay, customer availability, unlock requirements or the save format to compensate; no publication without her approval.
- **The consolidated response (2026-12-19, late):** [LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md](LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md), with decisions L1–L11. **Julie approved all (2026-12-19, late), L5 as Junction's new staff entrance,** and confirmed the new phone design. She added icon packs for sale at 20 Robux (she uploads the art) and the Robux wallpapers at 10 Robux instead of 5. The Studio order: T&L's readout, World's staff entrance, Gameplay's call rules, UI/UX & Phone's fixes, the wallpaper price window, the save; then Wave A. **Level 11 acceptance now rests on the call rules and Wave A built**; Wave A becomes Gameplay's main work after the rules. The phone's new look moves about 2–2.5 UI/UX & Phone sessions later for the playtest fixes. World's carton redraw waits behind the Junction bench. The Commerce Park sidewalk and bike lane are restored in Studio (World, 82b542f), for the next save.
- **Julie's further notes (2026-12-19, late):**
  - **Her decision:** "The first call to get for level 11 should be a courier job from the community center to the town hall", "a friendly introduction to WestBridge". The job exists: Mrs. Bennett's Town Hall Documents (the Community Center's lobby to Town Hall, Level 11, $250, 100 XP). Gameplay proposes how it becomes the first call; pay, XP and the unlock stay.
  - **Navigation (Gameplay):** a straight yellow line instead of the dots at times (screenshots 01, 05, 08), and at Junction the guide stopped at the building, so she had to find the sweep inside herself.
  - **World:** the sidewalk and bike lane in front of the Commerce Park sign are missing.
  - **She asked when the phone's new look goes in:** UI/UX & Phone reports what's built, what's left and what needs her.
  - **Her verdict:** "i will say that i loved it. I was excited when i got the new call."

**Levels 11 and 12 for Grind Line Test (Gameplay's slot 7, 2026-12-19, late; 30e9c90 and 3cc718e): saved as version 94. Julie published version 94 to Grind Line Test (2026-12-19, late) and is playing Levels 11 and 12 to look for issues.**
- **Julie's decisions:** publish Levels 11 and 12 so she can play them and look for issues; no Level 12 test start ("you can leave it at the 3000 xp i want to test it how others will see it / play it").
- **What's on:** version 6 outside Studio: levels to 12, the banked-XP rule and the six-level call window. The testers' shortcut (test saves at Level 10 or 11) is open to Julie's tester account. No pay, XP rates or prices changed; the Level 11 pay figures stay provisional.
- **Checked in Studio as a real player:** a version-5 save at Level 10 moved to version 6 with nothing else changed and earned its way into Level 11; Level 11 and 12 jobs rang and paid the card; 17 attributes, about 299 bytes; a clean log. 325 tests pass.
- **What it means for saves:** once a save opens on this build it's version 6, and version 92 or older can't open it ("This server is out of date"), so fixes go forward. The shortcut's test saves never touch a player's own save, though their numbers can show on Grind Line Test's leaderboards.
- **Follow-up (Gameplay):** the metrics' on-join step stops at Level 10, so a player who joins already at 11 or 12 isn't counted at that step.

**Gameplay's window fix (slot 6, 2026-12-19, late; e5ddc1c): saved as version 92. Julie published version 92 to Grind Line Test (2026-12-19, late).** It carries everything saved in versions 91 and 92; saves stay on version 5 with levels to 10. Julie then asked for Levels 11 and 12 in Grind Line Test (her approval of version 6's publication): Gameplay turns version 6 on and checks it, Executive Development saves, Julie publishes.
- **What changed:** the window job now works out each pane's outdoor side itself. A side is outdoors if there's open sky within 7.5 studs past the glass, so panes under awnings and canopies count. Vehicle glass and anything marked `NotWindow` are left out. No pay, XP or prices changed.
- **The read-only check:** Maplewood's 13 window buildings come out the same as before. Westbridge matches World's pane list on 16 of 17 buildings.
- **The exception, Lakeside:** 9 panes instead of 10. The pane under the 26-stud marquee has no open sky in reach on either side, so it's left out rather than cleaned from inside.
- **In Play:** Mrs. Becker's, Mr. Russo's and Ms. Harper's jobs laid out from outside (80, 60 and 75 spots a step), with no errors. 325 tests pass.

**Executive Development's turn (slot 5, 2026-12-19, late) and the coordinated save: version 91 (not published).**
- **Saved in version 91:** every department's late-evening work listed for the save. Before saving, 227 of 229 scripts matched disk. The two exceptions were expected: T&L's read-only `rides()` is held on disk on purpose, and one command-bar measuring script isn't a kit module.
- **Express Wash's lit trim (Q-T9):** the 22 joint caps are on the built arch; the outline reads as one line.
- **Long attributes:** 143 copies shortened (Motor Row's businesses, the Travel Center and Commercial Motors library pieces, and the two sign copies at the Enterprise Center). A scan of the whole place (164,534 instances) finds no game attribute over 50 characters, and Play starts with no "Removed invalid attribute" line. That was the last failure in Gameplay's G9.
- **Markers for Gameplay's jobs:** Commercial Motors' 9 spec stands are no longer taken for cars by detailing, and Premier's vehicle door and key cabinet are left out of window cleaning.
- **The repeat-route test, Studio run 1 (Q-T11):** normal loading, no leak. Four laps of QA's route: the server's instance count at Maplewood was identical after every lap, each pickup's 96 instances were all removed, and memory by category stayed flat. Figures in WESTBRIDGE_PERFORMANCE_GUIDE.md.

**Residential's turn (slot 4, 2026-12-19, late; ef933c8 and e279a8a, in Studio, not published).**
- **D4:** Studio 1A shows "Studio, Maplewood".
- **The first townhome:** 19 × 32 with the en-suite; 548 parts, no lights.
- **Apartments A:** five flats with stairs only; 1,391 parts, 9 lights, none casting shadows.
- **Checks passed:** stairs and headroom, every room reachable, walked as the existing player, no errors or attribute warnings.
- **The busiest views:** 167,000 triangles and 86 draw calls (limits 800,000 and 600). A phone check comes next.
- **For Julie (approval request part H):**
  - the townhome's window boxes are heavy (about 71,000 triangles a home);
  - the dogwood was taken out of the townhome's front garden;
  - the apartment beds were spaced out (trees kept).
  The townhome isn't copied to the other 15 lots until she answers.

**Gameplay's second turn (slot 2a, 2026-12-19, late; 6228b12 and 86323b6, in Studio, not published).**
- **Purchases (QA's G1–G5):** pass on a full save. Granted once, only after the save holds them; retries and doubled receipts never grant twice; leaving mid-receipt or mid-purchase loses nothing.
- **Jobs and settings (G6–G8):** a full save completes jobs (each paid once, one reached Level 12) and switches all settings and invite choices without snapping back.
- **Fixed during the turn:** a resent receipt naming only the id used to pick the next unowned wallpaper. It now resends for the same player and product.
- **G9:** fails only on L2, from map attributes over 50 characters (Motor Row's group and kit copies in its buildings). Executive Development fixes them in slot 5.
- **Studio's test purchase sheet** opens for a live wallpaper ("Your account will not be charged"). Buy wasn't tapped, so this goes to Julie as option E0.
- **Portraits:** the Westbridge portraits show in Contacts (Mr. Ortiz's, Mrs. Becker's).
- **Text fixes:** the naming fixes and the reward card's job title are in.
- **The window fix** (JobService finds each pane's outdoor side) is on gameplay/window-sides. It goes in after Executive Development's save, with a read-only check first.

**Fashion's turn (slot 2, 2026-12-19, late; 7518f07, in Studio, not published).**
- **Julie's avatar, by sight:** the cap, sunglasses, watch and backpack show over her own layered outfit. The vest shows, but her own crop top is drawn over its chest (corrected by Fashion; part F4). The runners can't show over its built-in sneakers, so they're no longer put on or sold to her, and the phone says why before anyone pays.
- **"✓ Wearing"** now means the piece shows.
- **Her clothes stay on:** nothing of a player's own is removed.
- **The three 1,024-byte repairs:** done.
  - The seven Threads testing notes are deleted (nothing read them), leaving no Threads attribute on the Player and freeing 109 bytes on the server.
  - A refused write now clears ThreadsOn instead of leaving a stale list.
  - The clothing pictures are kept on the server, not in attributes.
- **Checks:** a full Player and a full character passed. 323 tests pass.
- **Four fit questions** went to Julie as part F of the approval request: classic clothing on some Marketplace bodies, runners on blocky bodies and on tall feet, the vest over layered tops.

**The 2-player driving run (Julie started it; T&L drove both players in Studio, 2026-12-19, late).** Seven rows pass: asking, allowing and refusing a ride, passenger seat controls, parking, lights and horn, the bike. Both saves were unchanged, with no warnings. Two small faults, affecting testers only today:
- **Finding 1 (M4):** a passenger can get out while the vehicle is moving. Only the passenger's screen checks the speed, and the server doesn't check again.
- **Finding 2 (M7):** after riding the bike to the pickup and getting in, the bike button stays on "Get off", so the first tap does nothing. It predates today's changes.
- **T&L's proposal:** server-side fixes with tests, kept out of Studio until after the driving fix is published. Julie decides whether instead they go into this release.
- **Not judged:** smoothness, since the windows ran at 2–6 frames a second. It stays on Julie's Grind Line Test list, with her phone run.

**Levels 11 and 12: in Studio and tested (Gameplay, 2026-12-19, late; 91c0d94 and 8f463f1; not published).** Studio matched main for all 22 modules. Version 6 runs only in Studio (V6_APPROVED = false).
- **The progression:** levels go to 12. From 10 to 11 takes 1,400 XP, and from 11 to 12 takes 3,000.
- **The jobs:** Level 11 offers 8 Westbridge jobs, and Level 12 adds 9.
- **The introductions:** each comes at its own level, and none comes early.
- **The calls:** within the six-level window, 38 jobs are on offer at Level 11 and 40 at Level 12.
- **The reward card:** base pay, tip, quality, XP and star, with no travel or bonus rows. The pay figures are provisional until measured and approved.
- **The attribute fix on a full player:** a version 5 save moved to version 6 with 19 attributes and no payload warning. A forced update failure left the save untouched.
  - **The server's payload:** about 430 of 1,024 bytes, by Roblox's count.
  - **Not yet:** QA's full-limit job and purchase rows (G6–G8), in Gameplay's slot 2a.
- **Not checked:** real touch, two players, rejoining.
- **Text fixes in slot 2a (gameplay/receipt-hooks, 96bdefc),** under Julie's naming rule:
  - Ms. Shah, Ms. Reed and Ms. Harper (were Priya Shah, Miss Reed and Miss Harper);
  - 21 Maplewood call lines where a customer named themself without a title, now titled ("Mr. Wilson here"). If Julie prefers bare surnames there, they come out;
  - the reward card's title is now the job's own name ("Mrs. Becker's storefront windows");
  - a naming test now covers every customer.

**Gameplay's reconciled Level 11 and 12 jobs: APPROVED by Julie (2026-12-19, late; the approval table above)** (branch `gameplay/reconcile`, 9354d5a; not in
Studio yet; 313 tests pass). There are **17 jobs**: the inventory's 15 plus Mr. Sawyer's yard
cleanup and Mrs. Bennett's Town Hall lawn, both added during the build. The levels are proposed.
Pay and XP stay as in the game until the playtest measures them.

**The window's fallback, built for Julie's condition** (bd76599, 316 tests; proposed detail, for her to see in the playtest):
- **Too few jobs:** if fewer than 3 different jobs are free in the window, the nearest level below it comes back, a whole level at a time, until there are 3.
- **Preferred work:** when a preferred skill or course has nothing in the window, its nearest older work comes back too. Without this, Animal Care would quietly stop working from Level 10, and Automotive Care at 9–10.
- **Limits:** it never offers work above the player's level or work not yet unlocked. It never writes the save.
- **Calls under way:** a ringing call, a job in progress or a call-back never goes through the window.

**Gameplay's sizing rate for the expansion's figures:** about $125 and 50 XP per estimated minute, the provisionally approved Level 11 rate. Every job's figures still go to Julie after its time is measured.
- **Level 11, 8 jobs:**
  - storefront windows (Mrs. Becker);
  - frontage leaves (Mr. Ortiz);
  - warehouse sweep (Mr. Hayes);
  - forecourt pressure wash (Mr. Dawson);
  - exterior detail (Mr. Delgado);
  - yard cleanup (Mr. Sawyer);
  - Town Hall lawn (Mrs. Bennett);
  - Town Hall documents (Mrs. Bennett).

  The documents are Level 11's one delivery: Gameplay's call, since Town Hall isn't a business.
- **Level 12, 9 jobs:**
  - market restock (Mr. Ortiz);
  - dry goods run and kitchen supply (Mrs. Becker);
  - catering drop (Ms. Moretti);
  - Hartwell restock (Mr. Sawyer);
  - garment collection (Mrs. Chen);
  - linen delivery (Ms. Vasquez);
  - shop parcels (Mr. Hayes);
  - event setup (Ms. Parker).

  Mrs. Chen, Ms. Vasquez, Ms. Parker and Ms. Moretti are introduced at Level 12.
- **Three changed wordings, for Julie's approval:**
  - Mr. Russo: "Mr. Ortiz needs someone reliable";
  - Mr. Collins's Commons message split into Mrs. Bennett's at Level 11 and Ms. Parker's at Level 12;
  - Mr. Ortiz: "Harvest Foods next door…".
- **Done in code:**
  - the travel allowance and bonus are out (a job pays its pay plus the tip, and abandoning pays
    nothing);
  - 3,000 XP from Level 11 to 12;
  - Harvest Foods in every player-facing text.
- **The six-level window:** it's configurable (`Calls.LEVELS_BELOW = 5`).
  - Calls already ringing or accepted carry on when a player levels up.
  - Old customers stay in Contacts.
  - There's no extra weighting toward new jobs: the window already shifts the mix, and the playtest
    measures it.
- **Its effect on Maplewood, as Julie's examples set it** ("Level 10: Jobs from Levels 5–10"): from
  Level 7, Level 1's work stops ringing.
  - Levels 7–10 keep 13–16 job kinds (was 19–23) and 16–17 customers. The multi-stop routes stay.
  - It goes live with the version-6 publication. Until then, published Maplewood is unchanged.
  - The alternative, if Julie prefers: the window only from Level 11.
- **Pay note:** no amount was raised to replace the removed travel allowance (about $50–65 and 20–25
  XP a job). The playtest measures it, and any raise is Julie's call.

**The Level 11 expansion: four questions** (Gameplay, [WESTBRIDGE_LEVEL11_ASSIGNMENTS.md](../gameplay/WESTBRIDGE_LEVEL11_ASSIGNMENTS.md), 8f88dd8, redone on World's second audit 5ccddcf; nothing built).

**The inventory:**
- **The count:** 103 new Level 11 assignments on top of today's 8, so 111.
  - 85 are firm; 18 wait on read-only Studio checks. Even if every check fails, it's 93.
  - Each has at least about 75 seconds of real work. Rooms too small on their own are merged into one job per business, or held in reserve.
  - **By mechanic:** sweeping 18, windows 12, leaves 19, washing 19, mowing 12, cleanup 19, detailing 4.
  - **Held back:** 24 more, at Commerce Park's truck wells and van lanes, on the medians, and detailing the three delivery vans where they stand on the drives (inventory 4bc946d).
    - **Why:** a player on foot could be where a truck backs in for a delivery.
    - **What they wait for:** a rule that a job never runs while a vehicle uses its area and never blocks a delivery.
    - **Who builds it:** Gameplay, with T&L. It's code, not a new mechanic.
  - **The Enterprise Center:** 6 more, if Julie includes it.
- **The mechanics:** the 7 existing ones; none is new. Town Hall's documents stay the one exception.
- **Properties and customers:** 19 properties, 17 customers.
- **Most at once:** about 105 players, one per work area.
- **All at Level 11,** per Julie's rule, in two waves:
  - **Wave A:** 27 assignments at today's customers, needing no new ones.
  - **Wave B:** after these answers.
  - **Wave C:** the 24, after the vehicle rule.
- **Not counted:** the academy's part, still to come from T&L.

**The questions:**
1. **Level 12's four customers at Level 11?** Ms. Moretti, Mrs. Chen, Ms. Vasquez and Ms. Parker. Gameplay proposes bringing them in at Level 11 for their businesses' maintenance, keeping their logistics jobs at 12.
   - **The cost:** their four approved introductions move to Level 11 and need rewording, which Gameplay drafts for Julie.
   - **The alternative:** a second manager at each business.
2. **A new parks customer** for the Commons, the trail and Motor Row's walk (17 assignments), rather than Mrs. Bennett. It keeps calls varied.
3. **Five Motor Row managers:** Commercial Motors, Collision & Recovery, Auto Service, Economy Motors and Premier.
4. **The Enterprise Center's grounds at Level 11** (5 assignments, with a building manager), or none until it opens at Level 14.

**New customers need names and portraits.** Contacts show initials until the portraits come.

**Gameplay's own tuning:**
- **The window height limit stays at 12.** Raising it would lengthen Maplewood's live jobs for the same pay. Town Hall's, Sawyer's south and the Copper Spoon's kitchen windows go to the reserve list.
- **Leaves and washing** get separate areas wherever a property has both.

**The detached house at 32 × 26** (Residential, [picture 32](westbridge/32-residential-floor-plans.svg);
WESTBRIDGE_RESIDENTIAL_PLAN.md section 4).
- **The problem:** at 32 × 24, no layout fits both Julie's dressing room and a comfortable double
  bed.
- **The proposal:** 2 deeper at the back, with the porch, front and driveway unchanged:
  - a straight stair;
  - the dressing room (7.2 × 7) over the front door, between the landing and bedroom 1;
  - both bedrooms 11 × 14.6, with a double bed and room to walk at its side and foot;
  - a separate living room with a sofa, TV and coffee table;
  - a kitchen with a table for four and a fridge place;
  - the den, study, bathroom, driveway and fenced garden kept.
- **The garden** moves back 2 and keeps its size.
- **What waits on it:** the detached-house prototype.

**With it, the lot fix** (Residential 80a8a79, [picture 30](westbridge/30-residential-site-plan.svg); plan section 3).
- **The problem:** World found that in the approved site plan, the back gardens of detached homes 5, 6 and 7 cross North Avenue's south sidewalk by up to 4. It needs fixing at either size.
- **The fix:** move those homes forward on their lots, towards the crescent. Driveways and kerb cuts stay; only the front lawns shorten.
  - **At 32 × 26:** homes 1–3 forward 2, 5 forward 5, 6 forward 3, 7 forward 4.5. Homes 5 and 6 get gardens 8 deep instead of 10.
  - **At 32 × 24:** only homes 5, 6 and 7 move (5, 3 and 2.4), and every garden stays 10 deep.
- **After it:** every fence is at least 1 inside the street. The shortest front lawns (homes 5, 6 and 9) are 10–11 from porch to sidewalk.

Also done:
- the townhome at 19 × 32 with its en-suite (94c518f);
- apartments with stairs only.

**Correction, agreed with World:** with 5-deep front gardens, the townhome courtyard is 32 wide, not 30.

**Coming to Julie when ready (nothing to decide yet):**
- **The Enterprise Center: approved (Julie, 2026-12-19). Its construction is complete for this phase** (World: built to the approved plan in version 87; the sedan and SUV clear its circle, 468e7ec). **Still open:**
  - a driving playtest round the circle and lay-by, after T&L's fix;
  - its Maps entry (Dept 12);
  - Gameplay opening its desks.

  The upper floors and the hotel are left out by design. Sent for review on 2026-12-19, 9 views in `captures/enterprise-center/` (World, 8490eec). The floating planning labels in them show only in Studio's edit view.
- **Sedan A and SUV B's final visual and performance results,** before they replace any displayed
  vehicle (T&L).
- **The glass-front interior proposal:** whose interior shows when several players own the address
  (Interior Design).
- **The detached house's refined floor plan and the 19 × 32 townhome's measurements** (Residential).
- **The reconciled Level 11 and Level 12 job list,** and Gameplay's notes on eligibility (Gameplay).
- **Modern avatars and 3D layered clothing,** once Part R passes (Fashion). The proposal is ready:
  "F07.5 – Modern Avatar Compatibility: Options for Tops and Pants" (a Claude Doc,
  https://claude.ai/artifact/CxU1cy8Whwbjb5tYWoviZH).
  - **What it covers:** six of the 16 Threads pieces (the five classic tops and the jeans), four
    options, and five decisions.
  - **Recommendation:** option C. The six pieces get 3D layered versions, worn only on modern bodies
    that can't show classic clothing.
  - **Steps:** a body-type count, then the blazer trial, then a hoodie-and-jeans pilot, then the rest.
  - **Cost:** about 9 days and about 13 uploads, each approved by Julie. No Robux.
  - **Until then:** "Can't show on your avatar" stays.
- **Business & Economy's framework plan** (seven decisions, none urgent):
  [BUSINESS_FRAMEWORK_PLAN.md](../business/BUSINESS_FRAMEWORK_PLAN.md).
- **Also:**
  - the edge buffer (World's packet);
  - the Cedarbrook blueprint;
  - Downtown's businesses;
  - Marketing's launch decisions;
  - the final looks of Economy Motors, Auto Service, Junction and Town Hall.

**Approved 2026-12-19:** the Enterprise Center's concept
([picture 28](westbridge/28-enterprise-center-concept.svg)): a limestone podium, a glass tower
between limestone fins, a lantern crown with a bronze spire; 150 high, with the spire to 190. World
has built it (version 87). **Also approved:** Sedan A and SUV B as the library's designs (T&L,
6532046; built in the library in version 87, with their paint masks uploaded).

## 1. Public launch (Confirmed)

- The Grind Line does **not** launch publicly after Maplewood or at Level 10.
- **The minimum public launch is Level 30.** Core gameplay, progression and business systems must be
  structurally in place, playable and tested by then.
- Private publishing, internal development and controlled playtests are allowed and encouraged.
- The launch has to show what's different about the game:
  - start with nothing and earn from single jobs;
  - grow professional skills;
  - set up businesses and hire employees;
  - build wealth.
- Maplewood is the introduction, not the whole launch product.
- The Maplewood checkpoint marks the first district done, not a public release.

## 2. Districts

| District | Levels | Identity | Status |
|---|---|---|---|
| Maplewood | 1–10 | Neighborhood Hustler | **Built** (Milestones 1–7) |
| Westbridge | 11–20 | Independent Entrepreneur | **Confirmed** district; design **Proposed** |
| Cedarbrook | 21–30 | Established Business Owner | **Confirmed** district (single word, like Maplewood and Westbridge); design **Proposed** |
| Belmont | not set | possibly corporate wealth and sophisticated business | **Confirmed** reserved name; identity **Documentation only** |
| Rosewood Hills | not set | possibly exclusive estates and elite wealth | **Confirmed** reserved name; identity **Documentation only** |

Don't give Belmont or Rosewood Hills level ranges yet. (2026-12-23: Julie's six-district list in section 0 covers Levels 1 to 60 without them.)

**Maple Creek Valley** (recorded 2026-12-17; a planning consideration only): a future agricultural
district between Westbridge and Cedarbrook, with farms, a dairy, plant nurseries, greenhouses,
agricultural equipment, and farmland to buy or lease. It would supply Westbridge Produce, Harvest
Foods, restaurants, catering, florists and landscaping businesses. **No land is set aside and
nothing is built until you review the wider world map.** No level range yet.
**Julie, 2026-12-19:** the land for a proposed farming operation **near Hartwell Hardware and the
end of Westbridge** is kept free (section 13, Q-T7).

## 3. Game identity (Confirmed)

A career, business, wealth and lifestyle progression game with three pillars that support each other.

- **Career and business:**
  - individual jobs, professional experience, training and certifications;
  - independent contracting, business ownership, employees and managers;
  - commercial contracts, business expansion, property ownership and long-term wealth.
- **Lifestyle:** personal transport, clothing and accessories, home customization, residential
  upgrades, Fitness, personal achievements and luxury purchases.
- **Community:** customer relationships, community events, social activities, multiplayer,
  neighborhood identity and professional networking.

Rules that hold throughout:
- Players can move between professions; nobody is locked into one career.
- Lifestyle and community add to a career; they're never required for one. Lifestyle purchases
  never become career requirements.
- **No rebirth** that erases accomplishments, possessions or business progress.

## 4. Maplewood, levels 1–10 (Built)

- **Purpose:** the introduction. It teaches the basics in an enjoyable neighborhood.
- **What's built:**
  - residential, neighborhood and local business jobs;
  - customer relationships and Grind Line calls;
  - the Bank, Maps, Contacts, Shopping and Inventory apps;
  - professional equipment, the bicycle and the Garage;
  - the Running Club, Fitness and the Community app;
  - achievements, the Home app, clothing and the Wardrobe;
  - Messages, the Skills app and the Maplewood Professional recognition.
- **Keep the first ten levels fairly easy and rewarding.**
  - The target is still about 30–60 minutes of active play to Level 10, to be checked against
    real play.
  - The model says about 81 minutes (Phase 7.1, every job at its full Standard length). Real
    timings come from session 4 of [PLAYER_TESTING_GUIDE.md](../gameplay/PLAYER_TESTING_GUIDE.md).
- **Maplewood stays useful later.** Players can always come back to do jobs, visit customers,
  join events and keep their relationships.

## 5. Milestone 7A: bicycle cargo and multi-stop deliveries (Proposed, plan for review)

The next gameplay expansion after Milestone 7. It brings more efficient delivery work and builds
logistics systems Westbridge can reuse. The detailed plan, with recommended prices, pay and rules,
is [MILESTONE_7A_PLAN.md](../gameplay/MILESTONE_7A_PLAN.md) (2026-12-12, **Needs approval**; not
built). Its cargo and route design is for any vehicle, not only bicycles.

**Planned features:**
- front baskets, rear racks, delivery bags and panniers, with cargo you can see;
- capacity set by the equipped cargo accessories;
- several packages at once on multi-stop routes, each delivered to the right person;
- routes followed with the existing navigation;
- which vehicles may take which deliveries;
- Logistics skill XP;
- server-checked cargo and rewards.

| Level | Delivery opportunity (Proposed) |
|---|---|
| 1 | Single packages on foot (as today) |
| 5 | Double grocery and Threads deliveries with a bicycle basket |
| 6 | Double hardware deliveries |
| 7 | Triple grocery and Threads deliveries with upgraded cargo equipment |
| 8 | Triple hardware deliveries |
| 10 | Mixed-store delivery routes |

**Confirmed constraints:**
- single-package deliveries stay for players without a bike;
- today's hand-carried rules stay until cargo jobs exist;
- cargo accessories are working equipment, not clothing;
- the Threads backpack stays cosmetic, with no capacity.

**Needs approval** (in the 7A plan): equipment prices, delivery pay, XP and capacities.

## 6. Westbridge, levels 11–20 (Proposed)

**Master Blueprint (Milestone 12.1, Approved 2026-12-15):** [WESTBRIDGE_MASTER_BLUEPRINT.md](WESTBRIDGE_MASTER_BLUEPRINT.md).
**Greybox (Milestone 12.2, Approved 2026-12-15; the 35-site inventory approved):** [WESTBRIDGE_GREYBOX.md](WESTBRIDGE_GREYBOX.md).
**Streaming test (closed 2026-12-15: today's setting A, 3,000 / 3,000, approved and kept; stand-ins removed; clean greybox checkpoint = Grind Line Test version 20):** [WESTBRIDGE_STREAMING_TEST.md](WESTBRIDGE_STREAMING_TEST.md).
**First construction plan (Milestone 12.3, the Commons and Commerce Park, approved with conditions 2026-12-15):** [MILESTONE_12_3_PLAN.md](MILESTONE_12_3_PLAN.md).
**Earnings comparison ($125 per work minute provisionally approved; final pay after the real job times):** [WESTBRIDGE_EARNINGS_COMPARISON.md](WESTBRIDGE_EARNINGS_COMPARISON.md).
**Still open before launch (kept documented through Westbridge construction):** movement validation (security, SECURITY_REVIEW.md section 4; Server Authority stays off); persistence and shutdown checks (O8, O9) and the accumulated-XP save update; multiplayer checks (B3, O6, O15); Maplewood phone performance (B1). See [MILESTONE_12_3_PLAN.md](MILESTONE_12_3_PLAN.md) section 9.
- **Where:** north of Maplewood on Maple Ave's line, 1,200 × 940 studs, entered over Maple Creek by Westbridge Bridge.
- **Areas:** Westbridge Commons at the gateway, Commerce Park (the first Level 11 work), Motor Row, Downtown Westbridge, the Business District and Westbridge Residential.
- **Cedarbrook** is reserved to the east.
- **Homes** are built for interchangeable premium interiors.
- No construction before you approve the layout.

The commercial district. Players get there through the relationships they already have: Maplewood's
own customers introduce the bigger work. It isn't a separate pile of new jobs.

### Level 11: commercial pickups and deliveries from Maplewood's businesses

**Superseded 2026-12-19 (evening):** these supplier pickups and business deliveries are now Level 12's commercial services. Level 11 is Maplewood's kinds of work at a larger scale (the directive in section 0).

| Business | Who asks | Examples |
|---|---|---|
| Maple Market | Mr. Russo | produce distributor pickups, wholesale grocery orders, retail supplies, commercial inventory |
| Threads | Miss Harper | clothing wholesaler pickups, merchandise collections, retail inventory |
| Spoke & Pedal | Mr. Cooper | bicycle parts and accessories, equipment pickups, supplier deliveries |
| Hartwell Hardware | Mr. Wilson | tool supplier pickups, wholesale hardware, commercial supplies, warehouse collections |
| Community Center | Mr. Collins | flyers and promotional print, municipal documents, art supplies, sports equipment, donation packages, decorations, tables and chairs, event rentals |

Early assignments suit walking, bicycles and suitable personal vehicles. Larger ones should make
commercial transport worth buying.

**Places it might have:**
- suppliers and wholesalers: produce distributors, clothing wholesalers, bicycle parts suppliers,
  hardware warehouses, printers, sporting goods suppliers and event rentals;
- services and offices: municipal offices, commercial cleaners, restaurants and office buildings;
- vehicle dealerships, career and training facilities, and small business premises.

| Level | Major opportunity (Proposed) |
|---|---|
| 11 | Westbridge access and commercial pickups |
| 12 | Expanded commercial gig assignments |
| 13 | Larger deliveries and cargo van opportunities |
| 14 | Formal career guidance and an introduction to training |
| 15 | Start an owner-operated business |
| 16 | Hire a first employee |
| 17 | Multi-stop commercial contracts |
| 18 | More commercial vehicle capacity |
| 19 | Recurring commercial contracts |
| 20 | Business ownership milestone |

### Westbridge gameplay: the direction of 2026-12-17 (Confirmed direction; numbers Need approval)

Once Motor Row is approved, **gameplay and world construction go ahead side by side.** Each level is
developed, playtested and approved before the next one starts.

**Revised 2026-12-19 (evening):** Level 11 and Level 12 are now as in the directive in section 0. The specialised commercial jobs are Level 12's, and the systems listed under Level 12 below stay in the roadmap, with their order and unlocks reviewed with their plans.

- **Level 11, Commercial Services.** Maplewood's systems at commercial scale:
  - the work: sweeping, mowing, garden clean-up, grounds clean-up, leaf blowing, window cleaning,
    pressure washing, vehicle washing, interior cleaning, fence painting;
  - deliveries: produce, linen and commercial supplies, including multi-stop routes (the pickups and
    deliveries above are part of it);
  - where: Commerce Park, Motor Row and the academy;
  - larger areas and higher earnings than Maplewood;
  - equipment, skills, certifications and career history all carry over;
  - a Commercial equipment tier will be evaluated, subject to your approval.
- **Level 12, Commercial Operations.** New reusable systems: sorting, order picking, packing,
  barcode scanning, restocking, quality inspection, machine operation, basic food preparation and
  equipment handling.
- **Levels 13–20:**
  - advanced equipment;
  - vehicle deliveries;
  - forklift certification;
  - business ownership, employees and contracts;
  - the Class B and Class A licences.
- **Next for your approval, before anything is built:** the Level 11 job inventory, its economy, XP
  requirements, equipment requirements and the proposed assignments.
- **Not changed:**
  - all approved Maplewood gameplay, payouts, XP requirements and progression stay as they are;
  - Westbridge payouts, XP requirements, vehicle prices, equipment prices and qualification unlock
    levels are not final until you approve them.

### Motor Row (approved in principle 2026-12-17; the seven concepts approved 2026-12-17)

The seven businesses (Economy Motors, Premier Automotive, Westbridge Commercial Motors, Westbridge
Auto Service, Precision Auto Spa, Motor Row Collision & Recovery, the Westbridge Travel Center),
with the strip east of the Loop for Commercial Motors and the Spa. No rental center.
- The Cedarbrook reserve, the Commons, every existing tree and the Commerce Way extension corridor
  are kept.
- The Travel Center has **7 truck parking lanes and 2 diesel lanes**.
- Commercial Motors shows one of each kind of commercial vehicle.
- Each business gets its own architecture, branding, landscaping and signs; the three dealerships
  must not look alike.
- Highway rigs stay out of Westbridge's interior streets.
- **The seven architectural concepts are approved** (2026-12-17), each to keep its own identity,
  colours, signs and planting through construction. Refinements: a genuinely premium interior at
  Premier Automotive; Commercial Motors' vehicles and bays sized from the vehicle library;
  more depth and glass on Collision & Recovery's reception; a proper American travel center
  (store, lounge, showers, separate car and truck fuel, lighting, marked walking routes, signs).
- **How it is built:** working interiors with workstations for later gameplay, real vehicle
  sizes, lighting inside and out, optimized assets reused, reusable models saved to the asset
  library; the fleet yard reserve and the connector corridor kept free.
- **The revised site plan, the truck entrance and the clearance checks were approved 2026-12-17**
  (with the radius 40 truck apron and the 54 stop line setback). Construction goes **one business
  at a time, each sent for your review**, as Commerce Park did. No new gameplay, vehicle
  purchases, prices, payouts, XP or progression.
- **How a finished location is approved** (2026-12-18): on its visual quality, working access
  (players and future staff can reach every counter, shelf and room) and performance, not on
  perfection. The Travel Center was the first approved this way.
- **Next gameplay after Motor Row:** Level 11 commercial assignments, built on Maplewood's
  existing mechanics at a larger scale.

The plan: [MOTOR_ROW_PLAN.md](MOTOR_ROW_PLAN.md).

### Truck parking: three kinds (Confirmed 2026-12-17)

| Kind | What it is for | Where |
|---|---|---|
| **The Travel Center** | short stops between assignments, not storage | Motor Row (7 lanes) |
| **A commercial fleet yard** | storage for player-owned trucks and trailers: gated truck and trailer parking, trucking company offices, fleet spaces to rent, security lighting, dispatch | **reserved** north of Commerce Way on the Loop's east side (99 × 238); surveyed and kept free, **not built yet** |
| **A future freight terminal** | staging for loading, unloading and dispatch | at a district's edge (section 8, transportation careers) |

More truck parking near Cedarbrook and other towns comes later. **Vehicle storage** (Proposed): with
36 players a server can't show every owned vehicle, so vehicles and inactive fleets wait in storage
and only the one a player takes out appears (VEHICLE_LIBRARY.md section 5). The design and its limits
need your approval.

### Fuel (Confirmed 2026-12-18; documentation only, not built)

How fuel will work once vehicles can be driven. **Nothing is built yet:** no fuel use, fuel gauge,
prices, working pumps or payment screens.
- **Vehicles an NPC employer provides** for a player's work never need refuelling.
- **Player-owned motor vehicles need fuel.** Bicycles use none.
- **Fuel is used only while driving**, not while a vehicle is parked, waiting or stored.
- **Paying:** the cost of fuel bought is taken automatically from the right bank account (the
  player's own, or their business's for a business vehicle), with no payment screen.
- **Where:** the Westbridge Travel Center's car pumps and diesel lanes are the first fuel station;
  later towns get their own.
- **Not now:** fuel mechanics, prices or payment screens. Also not now: laundry, shower, vending
  machine, fatigue or other lifestyle mechanics. The Travel Center's washers, showers and vending
  machine are scenery and future workstations only.

The vehicle side of this is in [VEHICLE_LIBRARY.md](VEHICLE_LIBRARY.md) section 13.

### A connected world (Proposed)

Maplewood, Westbridge and Cedarbrook should join up, with players travelling between them by their
own transport, as far as technical limits and performance allow. The plan includes:
- connected roads, sidewalks and bicycle-friendly routes;
- district entrance signs and landscaped transitions;
- commercial traffic and clear navigation.

Eventually a player can ride their bicycle from Maplewood into Westbridge.

### Westbridge development backlog

- **Bicycle Club** (added 2026-12-13, from Milestone 8 planning). A scheduled community ride, like
  the Running Club, on EventService's `Route` plug-in with bike checkpoints. Maplewood is too small
  for a meaningful cycling route today. Once districts connect, a ride from Maplewood into
  Westbridge and back makes it worth doing. It reuses the bicycle, the event schedule, invitations
  (Milestone 8) and the pacers (as riders).

**Before Westbridge is built (Confirmed requirement, 2026-12-12):** establish a reliable
performance baseline (Studio showed about 7 FPS during the Phase 7.6 tests, which doesn't measure
the published game) and evaluate:
- world streaming and district loading;
- client memory and asset replication;
- NPC population, vehicle traffic and environmental rendering;
- multiplayer scalability;
- don't assume every district is loaded at once;
- keep today's look and environmental shadows.

StreamingEnabled stays off until then (deferred in Phase 7.6). No streaming experiments during
Milestone 7A without separate approval. Approved shadows and visual quality aren't reduced
without your approval.

### Commercial vehicles (Proposed)

**The master vehicle library (2026-12-17):** [VEHICLE_LIBRARY.md](VEHICLE_LIBRARY.md).
Transportation & Logistics keeps one approved base model of each vehicle, with liveries for each
business, instead of each session making its own. Its scope:
- **bicycles:** standard, commercial cargo, and later variations;
- **passenger vehicles:** compact, sedan, SUV, premium, and later luxury and performance;
- **light commercial:** pickup, heavy-duty pickup, utility truck, courier van, cargo van;
- **medium and heavy:** box truck, refrigerated box truck, tow truck, day cab and sleeper tractors,
  pup trailers, 48- and 53-ft dry vans, refrigerated trailers, flatbeds;
- **equipment:** forklifts, pallet jacks, and later agricultural and specialty equipment.

Levels 11–13 vehicles come first. Buildings are designed around the vehicles' real sizes. The
approved bicycle mechanics are unchanged. No new purchasing, pricing, fuel use or vehicle unlock
rule is added without your approval.

- **Types:** compact cars, pickup trucks, sprinter-style cargo vans, service vehicles, box trucks
  and more fleet vehicles.
- **Reusable, configurable properties:** price, unlock requirements, speed, cargo capacity,
  category, compatible assignments, personal or business ownership, employee assignment and fleet
  management.
- **Needs approval:** prices, maintenance, insurance, financing and operating costs.

### Warehouse equipment and forklift work (Planned 2026-12-16; documentation only, not built)

The forklift at WB Produce will become **fully operational for future warehouse assignments**,
not stay decorative. The gameplay mechanics are **not built yet**.

**What the forklift will eventually do:**
- drive;
- raise and lower its forks;
- collect pallets;
- carry merchandise;
- load trucks.

**The pallet jack** follows the same path, for short moves at ground level.

**Reusable across Commerce Park.**
- One shared forklift, pallet jack and pallet (`tools/westbridge-build/CPKit.luau`), recoloured per
  business, so every warehouse uses the same equipment and the same future controls.
- The forklift is already built in separate pieces (body, mast, forks) so the forks can rise and
  the mast tilt.
- Each one is marked `Operational = false` until the mechanics arrive.

**Designed in now.** Every warehouse follows the warehouse standard in MILESTONE_12_3_PLAN.md
(section 3):
- shelving that a forklift can reach;
- aisle widths of at least 11, and 12–13 in new buildings;
- standard pallet sizes;
- a marked staging lane at every dock door;
- dock doors that a forklift with a load fits through;
- a marked forklift parking bay where the work starts and ends.

**Provisional minimum standard (2026-12-17):** measured at the academy after its forklift changes
([WAREHOUSE_STANDARD.md](WAREHOUSE_STANDARD.md)): rack aisles 15.5, pallets the usual way round,
beam levels every 6.1, staging off the levelers, the forklift bay out of every lane, 8.5 overhead
above the top beam, walkways 0.6 from forklift lanes. **The academy's forklift adjustments were
approved 2026-12-17** (aisle 15.5, pallets the usual way round, beams at 6.1 and 12.2, the forklift
bay and charger between the dock doors), and the standard is the construction standard for every
new warehouse and storage area, in Westbridge and later towns. The older warehouses were audited;
each change to an approved building is reported to you first and made only with your approval.
- **Corrected (approved 2026-12-17):** Lakeside Event Rentals' crate rack stood 2.4 into dock 3's
  lane. Its bays went from 7 to 6.2 and it moved 1 north: every item kept, its end 0.7 clear of
  the door, 3.8 of clear floor left at its other end for the forklift, the aisle unchanged.
- **The warehouse corrections, closed 2026-12-18** ([WAREHOUSE_CORRECTIONS.md](WAREHOUSE_CORRECTIONS.md)):
  the minor corrections (walkways, staging, equipment parking) and the larger changes approved
  2026-12-18, saved in Grind Line Test version 58.
  - Produce's racks re-laid with two 15.5 aisles.
  - Harvest's top rack level taken off, and its cold store raised inside the approved building.
  - Star Laundry's outgoing docks worked by pallet jack, its forklift parked between docks 2 and 3;
    the hand-wash door moved.
  - Sawyer's rack 2 removed, all its stock kept.
  - Lakeside's shelf levels lowered.
  - Brightwater's loads capped and its aisle lights raised.
  - Two standard pallets a bay in every rebuilt rack.
  - Checked: forklift and pallet jack moves, people's routes and the dock lanes. +8 parts, no
    lights added; every warehouse view draws less than at its last reading (PerfViews,
    2026-12-18).
  - Kept for gameplay testing ([MASTER_TEST_CHECKLIST.md](../gameplay/MASTER_TEST_CHECKLIST.md),
    Q-F): Harvest's cold-store aisles, Sawyer's rack 1 and drywall stack, Star Laundry's jack at
    the wrapper.

**Approved for exploration (2026-12-17), not built:** tight steering, a slow precision-driving
mode, forgiving pallet alignment, phone-friendly lift and lower controls, and clear markers for a
correctly placed pallet. Forklift work should need skill but stay enjoyable; players shouldn't need
real forklift experience to finish an assignment.

**Needs approval later:**
- the controls (phone first);
- which assignments use the forklift, and at what level;
- pay and XP;
- what happens when a load is dropped (no financial penalty is the starting assumption);
- whether the equipment is shared by players in the same server.

**Who can drive:** only players who hold the **Certified Forklift Operator** credential (section 8,
"Vocational training and certification").

**One training system for every warehouse** (confirmed 2026-12-16): the same course and credential
unlock the forklift at WB Produce, Harvest Foods and every later Commerce Park warehouse. No
business gets a training system of its own.

### Linen and laundry partnership (Confirmed 2026-12-16; documentation only, not built)

Two separate Commerce Park businesses work together, so the linen trade creates transport,
warehouse, forklift, laundry and delivery work without duplicating a business.

| | **Brightwater Linen** (site 32) | **Star Laundry** (site 6, the commercial laundry) |
|---|---|---|
| What it is | A commercial linen rental, supply and distribution company. It owns the linen stock | A commercial laundry processing facility |
| What it does | Supplies restaurants, hotels, caterers and private events; collects used linen; stores, picks, packs and dispatches clean linen | Sorts, washes, dries, folds and packs linen; keeps its own customers too (Threads' garments, the Community Center's towels) |
| What it doesn't do | No washing: it has no washers or dryers (approved as built, 2026-12-16) | No linen rental or delivery rounds to Brightwater's customers |
| Built | Version 29, approved | Version 30, approved (approval checks in version 31). Soiled linen comes in at dock 1 and the linen transfer door, clean goes out at docks 2 and 3 only |

**The two transfer runs** (checked in version 31):
- **Soiled:** Brightwater's bagged returns, by van or cart, from its van door straight across the
  yard to Star Laundry's linen transfer door (46 apart, in line, ramps at both doors). The door
  opens onto the laundry's soiled side.
- **Clean:** wrapped pallets and carts by truck, from Star Laundry's clean docks 2 and 3 to
  Brightwater's clean docks 2 and 3. Clean linen never goes back through the transfer door.

**Laundry cycles let players multitask** (the design rule for the laundry jobs):
- **A loaded machine runs on its own,** freeing the player at once.
- **Four washers and five dryers** let loads overlap.
- **Each machine shows its state** (idle, running with time left, done) on its display, from
  across the floor and on the phone.
- **Finished loads wait safely;** nothing spoils.
- **Pay is for the work, not the waiting.**
- **Each machine keeps its own load** by its station number, so several cycles run at once and in
  multiplayer each load belongs to whoever put it in.

Every machine and workstation carries `Station`, `StationNumber` and `Area` attributes for this
(MILESTONE_12_3_PLAN.md, Star Laundry's approval checks).

**The linen loop:**
1. **Clean out:** Brightwater picks linen from its racks, packs the orders and sends them from
   docks 2 and 3 (trucks) or the van door (vans and bicycles) to restaurants, hotels, caterers and
   events.
2. **Used linen back:** the same rounds collect used linen. It comes in at dock 1, "soiled in",
   and waits bagged in Brightwater's soiled-linen room, kept apart from the clean stock.
3. **To the laundry:** a truck or van takes the bagged linen from Brightwater to the laundry next
   door, a short run inside Commerce Park.
4. **Processing:** the laundry sorts, washes, dries, folds and packs it.
5. **Clean back:** the laundry sends it back wrapped on pallets; Brightwater unloads it with the
   forklift and puts it away in its racks, ready to go out again.

**Future gameplay it supports** (each needs its own approval, with pay and XP):
- clean linen deliveries to restaurants;
- used linen collection;
- sorting, washing, drying and folding assignments (at the laundry);
- commercial order preparation: picking and packing at Brightwater;
- forklift loading and unloading, with the shared Certified Forklift Operator credential;
- the transfer runs between Brightwater and the laundry, both ways;
- multi-stop commercial linen routes;
- private catering and event linen deliveries;
- hotel supply contracts (once the hotel exists).

**Levels, as in MILESTONE_12_3_PLAN.md section 3 (proposed):**
- **Brightwater:** Level 11, fresh linen delivery (tablecloths and towels to the Community Center
  and Town Hall); 13, van rounds; 17, restaurant row and the hotel on one run; 19, recurring linen
  agreements.
- **The laundry:** Level 11, garment collection and fold and sort; 12, small collection routes;
  13, van routes; 17, multi-stop rounds; 19, recurring service agreements.
- **Skills:** Logistics for the deliveries and transfers, Cleaning for the laundry work.
- **Ownership (15+):** a player laundry or cleaning business can take on rounds for either.

**Already reserved in Brightwater** (inert service points for later):
- the soiled returns room and dock 1;
- the clean deliveries lanes;
- the fleet bay at the van door;
- both picking aisles;
- the forklift bay;
- the packing area;
- the linen counter.

The laundry gets matching points when it is built: soiled intake, the wash floor, finishing, and
clean dispatch.

**Needs approval later:**
- whether linen stock is tracked as a real count that runs short, or is unlimited;
- the timings, pay and XP of each assignment;
- whether a player can run the whole loop alone, or it is split between players and businesses.

### Westbridge Transportation & Logistics Academy (Confirmed 2026-12-16; site 36 and the yard Approved 2026-12-16; corners A, B, C and G for tractor-trailers Approved 2026-12-16; built in Grind Line Test 2026-12-17, version 43; corrected and completed 2026-12-17 for final approval, version 45)

The planned forklift training and the planned CDL school are now one academy. Both programs share
a training warehouse, two loading docks, a training fleet and an outdoor maneuvering yard sized
from the real CDL skills test. The plan is
[TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md), with the pictures
[17-tractor-trailer-junctions.svg](westbridge/17-tractor-trailer-junctions.svg) (the corner
changes, approved), [16-transport-academy-yard.svg](westbridge/16-transport-academy-yard.svg)
(the yard) and [15-transport-academy-location.svg](westbridge/15-transport-academy-location.svg)
(the location).

- **Location (Approved 2026-12-16):** site 36, the strip between Westbridge Loop and the world's
  west edge: x −698..−594, z −876..−460, 104 × 416.
  - It's part of Commerce Park, whose district now runs from the world's edge (x −700) to x −200.
  - Also approved: the separate gates for cars and trucks, the buffer to the homes, the shared
    forklift and driving training, and the fence and planting along the world's edge.
- **Site 16a released (Approved 2026-12-16):** the academy replaces the Enterprise Center's
  training annex as the forklift course's home, and gives commercial driving its home.
- **The yard for Class A and Class B (Approved 2026-12-16):**
  - the building and training warehouse combined, with two shared docks;
  - a one-way yard with a covered inspection bay and cargo securement area;
  - a skills pad of two long lanes and a six-bay fleet shed;
  - a fleet of 2 vans, 2 box trucks and 2 tractor-trailers for Class A: **a day cab with a 28-ft
    pup trailer** (your change, 2026-12-16; it replaced a 33-ft trailer). The pup is the
    introductory Class A vehicle; standard 48- and 53-ft trailers are kept for the transportation
    careers later.
  - It all fits in 104 × 416; every move was checked with a truck turning simulator.
- **Class A on Commerce Park's streets (Approved 2026-12-16; confirmed for the pup 2026-12-17):**
  Class A shouldn't stay in the yard for good.
  - Every left turn already fits a tractor-trailer. On right turns its trailer runs onto the kerb
    at three square corners, with the pup as with the 33-ft trailer.
  - Approved: round those three corners, gate 2's corner and site 10's corner (picture 17):
    - Copper Spoon's corner (15) and WB Produce's corner (15): the pup needs 10 and 11, but you
      kept 15 for more room, especially for players on phone controls;
    - the Loop's bend (20; WB Produce's accessible stall moves one space north, with a curb ramp to
      the walkway and a grass island, and the car park has one space fewer);
    - gate 2's corner (12, inside the academy);
    - site 10's corner at Commerce Way and the north arm (20, approved 2026-12-17).
  - Buildings, landscaping, lamps, signage and Westbridge's character stay. Stop lines (approved
    2026-12-17): the Service Road's northbound line at Commerce Way moves back 4; the rest stay.
- **The 28-ft pup (Approved 2026-12-17):** the introductory Class A trailer. Rechecked with it, the
  yard fits with more room and nothing in it shrinks; the academy's footprint and yard dimensions
  stay as they are.
- **Construction (go-ahead 2026-12-17; built 2026-12-17, version 43, for review):** the academy,
  its yard and fleet, and the road changes, in Grind Line Test only (TRANSPORT_ACADEMY_PLAN.md
  section 12). The crosswalk over the Loop at Commerce Way was built with the completion below.
  **Corrections for final approval (2026-12-17):** the stair beside the enrollment counter rebuilt
  as a half-landing stair with guards and handrails; Copper Spoon's and WB Produce's corners pulled
  back to 18 (approved 2026-12-17) with their curb ramps let into the sidewalk (site 10's ramp too); the fleet shed's
  pines moved clear of its wall, boxwoods along it; ENROLLMENT; five classroom posters; a
  continuous warehouse walkway. The checks rerun with the fleet models' own sizes all fit. Real driving,
  several players at once, phone driving and the unfinished gate 2 check stay on the testing
  checklist (Part Q, Q4 to Q7).
  **Completed for final approval (2026-12-17, version 45):** the rooms and stairwell lit, and the
  fleet shed lit by high bays, two per bay (after your phone playtest); 41 lights, none casting
  shadows; the last old curb ramps let into the sidewalks;
  the crosswalk over the Loop, its stop line 5 back; the stair walked by a player; the lettering's
  draw calls cut with no visible change; the fleet, warehouse and training equipment, the stair and
  the posters saved in the asset store for future towns. Forklift clearances were measured; changes
  1–3 were approved and built the same day (pallets the usual way round, a 15.5 aisle, beams at 6.1
  and 12.2, the forklift bay and charger between the dock doors), verified, and written up as the
  provisional minimum warehouse standard ([WAREHOUSE_STANDARD.md](WAREHOUSE_STANDARD.md)). The
  three right turns that still don't fit are documented; Star Laundry's corner matters for the
  future deliveries (section 3 of the plan).
- **Commerce Park's docks:** a pup backs into the Service Road's docks when the dock opposite is
  empty; parked, it stays out of the travel lanes but stands about 2 into the bike lane, so the
  future delivery gameplay must keep cyclists safe too (checklist Q-D3). Site 10's docks face a side
  truck court at least 95 deep (approved 2026-12-17) so rigs never back across a sidewalk.
- **Several players at once:** stations are booked one player each. Moves through the court, gate 2
  and the shed's aisle take turns, with two holding points.
- **Qualifications:** Certified Forklift Operator, Class B and Class A stay separate.
- **Highway tractor-trailers (48- and 53-ft trailers) are kept for later.** The academy doesn't grow
  for them. Routes between towns are planned for them, ending at a freight terminal at a district's
  edge. See "Transportation and logistics careers" below.
- **Unchanged:** one forklift course and one Certified Forklift Operator credential; no new
  gameplay; pay, XP, Maplewood and Server Authority as they are.

## 7. Cedarbrook, levels 21–30 (Proposed)

The third district, and the last one needed for the public launch.
- **Mood:** prosperity, established business ownership and better-paying customers. It's clearly
  wealthier than Maplewood, but not the top of the game's wealth (that's Belmont and Rosewood
  Hills).
- **Look:**
  - upscale homes with pools, fine landscaping, executive townhomes and condominiums;
  - professional offices, upscale restaurants and premium shops;
  - car dealerships, real estate agencies, golf and country club facilities and private event
    venues;
  - parks, lakes and walking trails.

  It keeps the premium stylized-realistic direction. It must not feel like Maplewood with bigger
  houses: the architecture, landscaping, businesses, customers and economy all reflect a richer
  community.
- **Premium services:**
  - advanced landscaping, luxury garden care and pool maintenance;
  - premium cleaning and luxury car detailing;
  - private event setup;
  - property maintenance, commercial property services, real estate support and property
    management;
  - high-value deliveries and recurring residential contracts.
- **Maple Creek Trail extension (Confirmed requirement, added 2026-12-16; not built yet):** extend
  Maple Creek Trail from Westbridge into Cedarbrook, creating a continuous scenic recreational
  cycling and pedestrian network. The trail passes through:
  - parks and greenbelts;
  - lakes and waterfronts;
  - tree-lined residential neighborhoods;
  - scenic bridges and natural areas;
  - rest areas with benches and decorative lighting.

  It supports Cycling Club events, long-distance challenges, Fitness XP and social group rides.
  Its signs follow the recreational trail-sign standard set on Maple Creek Trail (square
  dark-walnut posts with gabled caps; the dark green board with cream lettering mounted between
  them; TECHNIQUES.md). **Connection point reserved in Westbridge:** the trail's east end (x 580,
  z −335 to −327, on the greenbelt south of Maple Creek) heads straight east along the creek toward
  the Cedarbrook reserve (x 760 onward). The strip from x 580 to 760 along the creek is kept free of
  buildings, and the trail's west end (x −580) is kept open the same way for later districts.
- **The architectural reference for its luxury commercial buildings (Confirmed, the user's
  direction 2026-12-18):** Premier Automotive on Motor Row (MOTOR_ROW_PLAN.md, Step 7; built in
  version 82). Its full-height glass in slim charcoal frames, the travertine end wall, the floating
  white roof blade over a shadow gap, the low black granite monument sign, the quiet planting round
  a single red maple, and inside, polished stone, walnut, warm light that casts no shadows, and a
  lounge apart from the sales floor. Its lit display plinth and turntable podium are in the shared
  library for Cedarbrook's dealerships and premium shops.

| Level | Major opportunity (Proposed; set in Cedarbrook's own design plan) |
|---|---|
| 21 | Cedarbrook access |
| 22 | Premium property maintenance |
| 23 | Luxury automotive detailing |
| 24 | Private event service contracts |
| 25 | Real estate career opportunities |
| 26 | Hire a business manager |
| 27 | Operate multiple businesses |
| 28 | Larger property management contracts |
| 29 | Expand operations across districts |
| 30 | Established Entrepreneur milestone |

**Where the player lives (Proposed; housing, prices and real estate need their own plan):**
1. A basic Maplewood studio.
2. Working for neighborhood customers.
3. A business in Westbridge.
4. Servicing premium Cedarbrook properties.
5. Eventually a better home in Cedarbrook itself.

**Decided 2026-12-13:** home invitations and visits come with **private property**, as a benefit
of owning it. The starter apartment stays personal: furniture and decoration only. The saved design
is in [FUTURE_PROPERTY_BACKLOG.md](FUTURE_PROPERTY_BACKLOG.md).

## 8. Systems that grow across districts

### Professional skills and careers

- **Built:** the seven independent skill XP tracks (Phase C1) and the read-only Skills app (7.5).
- **Confirmed:** professional skills stay separate from:
  - regular XP;
  - Fitness XP;
  - business progress;
  - wealth;
  - reputation.
- **Confirmed:** players can grow several skills. Career guidance will recommend opportunities
  from real work history, never permanently restricting a choice. A landscaper can still go into
  real estate, logistics or automotive work.
- **Approved for Milestone 9** (2026-12-13; advanced assignments and business-specific requirements are deferred to Westbridge):
  - formal skill levels;
  - training and certifications;
  - advanced assignments;
  - career recommendations;
  - multiple qualifications;
  - business-specific requirements.

### Vocational training and certification (Approved 2026-12-16; space reserved, mechanics not built)

**Where (changed 2026-12-16):** the **Westbridge Transportation & Logistics Academy**, site 36 in
Commerce Park (the section above and [TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md)).
- It has a training warehouse, two docks, a training fleet and a maneuvering yard.
- **The training annex at the Enterprise Center (site 16a) is released.** It was reserved beside
  the Enterprise Center as a 60 × 42 hall with a small yard. It goes back to an unassigned
  Downtown infill block. Its greybox blocks in Grind Line Test stay until that area is built.

**The first course: forklift certification.**
1. **Basic controls:** driving, steering and raising and lowering the forks.
2. **Pallet handling:** collecting, carrying and placing pallets.
3. **A final simulated loading assignment:** loading a trailer at the training dock.

- **The reward:** passing earns a permanent **Certified Forklift Operator** credential. It unlocks
  forklift assignments throughout Commerce Park.
- **The rules:**
  - free;
  - repeatable;
  - mobile-friendly;
  - about 3–5 minutes;
  - no financial penalty for failing.

**One framework for every trade.** The course system is built once and reused for future
vocational training, including:
- commercial driving;
- culinary arts;
- automotive detailing;
- event management;
- other professions.

**Each course defines:**
- its stages;
- its pass checks;
- its credential;
- what the credential unlocks.

**How credentials fit the skills system:**
- They're separate from regular XP, skill XP, wealth and reputation (Milestone 9's approved
  "training and certifications").
- They're never lost.
- Career guidance can recommend a course from a player's work history.

**Not built yet.** The space is reserved now; construction of the district continues first.

**Needs approval later:**
- any XP or pay for passing;
- the levels at which each course opens;
- the course designs after forklift.

### Business ownership (Confirmed as a launch requirement; design Proposed)

**Department 05's status and proposed framework (2026-12-19):** [BUSINESS_FRAMEWORK_PLAN.md](../business/BUSINESS_FRAMEWORK_PLAN.md).

- **First businesses** grow out of work already done:
  - landscaping;
  - residential and commercial cleaning;
  - dog walking and pet care;
  - automotive detailing;
  - window cleaning;
  - courier and delivery;
  - property maintenance.
- **One reusable business system with configurable categories**, not one system per profession.
  It covers:
  - registration and startup costs;
  - ownership and a business bank account or records;
  - revenue, expenses and profit;
  - equipment, commercial vehicles and employees;
  - customer and recurring contracts;
  - expansion and management.
- **Later:** several businesses per player, with managers so the player doesn't do every job.
- **Needs approval** (its own economic design): employee automation, profitability, offline income
  and operating expenses.

### Transportation and logistics careers (Recorded 2026-12-16; future opportunities, not gameplay now)

Transportation and logistics will be an important career and business across The Grind Line. This
is the progression you set out. **These are future opportunities, not instructions to build
gameplay now;** each step gets its own design and approval when its milestone comes.

1. **Local delivery driver:** vans, making local deliveries in town.
2. **Commercial box truck driver:** the Class B qualification, trained at the academy.
3. **Class A tractor-trailer driver:** the Class A qualification on a day cab with a 28-ft pup
   trailer (the introductory Class A vehicle), trained at the academy, then on Commerce Park's
   streets. Standard 48- and 53-ft trailers come with the later steps.
4. **Independent owner-operator:** a player owns their truck and takes their own loads (through the
   business ownership system above).
5. **Transportation company owner:** a registered company with its own customers and contracts.
6. **Fleet owner:** several trucks and hired drivers (employees and managers, below).
7. **Regional transportation and logistics company owner:** routes between towns, with a freight
   terminal at a district's edge.
8. **Large-scale distribution and logistics enterprise owner:** terminals, warehouses and fleets
   across the towns.

What's already planned for it (documentation only, nothing built):
- **Three separate qualifications:** Certified Forklift Operator, Class B and Class A, each earned
  on its own ([TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md) section 6).
- **Highway tractor-trailers (48- and 53-ft trailers) are kept for a later expansion.** The academy
  doesn't grow for them.
- **Routes between towns are planned for the 53-ft highway rig.** Highway rigs end at a freight
  terminal at a district's edge, and pups, box trucks and vans make the trips into town, so no
  district has to be rebuilt. The Eastgate Connector and Cedarbrook Road are designed for it from
  the start.
- **Site 10's cross-dock** is already planned as the natural home for a player's courier business; its
  docks should face an off-street truck court (TRANSPORT_ACADEMY_PLAN.md section 4).

### Employees and managers (Proposed; not in the current milestone)

- **Employees:** hiring, job assignment, qualifications, wages, productivity, assigned equipment and
  vehicles, contract completion and reports.
- **Managers:** supervising staff, schedules and contracts, running operations, and handling
  several locations.

The aim is to move the player from doing jobs to running a growing business.

### Beyond Level 30 (Proposed)

- **Level 30 is the minimum launch, not the cap.** Build for Level 60 and possibly beyond.
- **Later stages might include:**
  - industrial businesses, larger fleets, regional operations and corporate ownership;
  - acquisitions;
  - real estate portfolios and investments;
  - luxury property;
  - elite professional networks.
- **Belmont and Rosewood Hills** are reserved for this.

### Premium Home Design Kits (Confirmed future monetization feature, 2026-12-15; Documentation only)

Complete, professionally coordinated interiors, sold for **Robux only**. Nothing is built, and nothing in the game presents it yet. It doesn't interrupt current work or the movement bug.

- **Made for one home.** Each collection is designed for one property model and its floor plan, so every piece sits in the right place and the whole interior is cohesive.
- **What a collection includes:**
  - painted walls and flooring;
  - paintings;
  - furniture;
  - a complete kitchen;
  - bathroom furnishings;
  - lighting;
  - window treatments;
  - decorative accessories.
- **Preview first:** the player sees the whole interior before buying.
- **Owned for good:** a purchased collection is permanently owned. It can be reapplied, or switched with another owned collection, at no extra charge.
- **Where:** a **Design Collections** section in the future Home app.
- **Cash options stay.** The cash furniture and decorating options (HOME_CATALOG.md) remain. Premium collections are cosmetic only: no career or financial advantage.
- **Architecture:** Westbridge and Cedarbrook homes must be built so a complete interior can be swapped in. That means named furniture spots per room, paintable wall and floor surfaces, and kitchen and bathroom fixtures that can be exchanged. Maplewood's homes would need the same before they get collections.
- **Fits the Robux framework** ([ROBUX_FRAMEWORK.md](../gameplay/ROBUX_FRAMEWORK.md)): cosmetic, shows exactly what you get, the cash route stays, and nothing owned is taken away. Each purchase is recorded once in the save, so switching back costs nothing and a restored save keeps it.
- **Needs approval:** pricing and each individual design collection.

### Phone Personalization: ringtones first (Proposed, 2026-12-15; Documentation only)

Customizable ringtones, as the first part of a phone personalization system. Nothing is built. The current ringtone, vibration, ringing and Answer button stay exactly as they are until you approve otherwise.

- **Players can:**
  - browse ringtones in the phone's settings;
  - listen to a preview before buying or choosing one;
  - buy additional ringtones and own them permanently;
  - switch between owned ringtones at any time.
- **Saved:** the chosen ringtone is kept after leaving and rejoining, next to the existing vibrate setting.
- **When it plays:** the chosen ringtone plays whenever a customer calls. Vibrate mode still replaces it with a buzz.
- **Three kinds, for consideration:**
  - free;
  - in-game cash;
  - premium Robux.
- **Sounds:** every sound must be original or appropriately licensed for use in Roblox, with its source recorded.
- **Built to grow:** one personalization catalog, so phone cases, wallpapers, notification sounds and interface themes can be added later without a new system. Each entry has a kind, a price and a currency (Free, Cash or Robux, the existing `currency` field).
- **Fits the Robux framework:** cosmetic only, and cash or free options always exist alongside Robux ones.
- **Needs approval:** pricing and the sound selections.

### Departments (Confirmed 2026-12-17)

The work is organised in departments. They don't each need their own session yet.

| Department | Looks after |
|---|---|
| **World Development** | districts, streets, buildings, landscaping, signs; the world's performance |
| **Residential Development** | homes, including Maplewood's 35 purchasable properties |
| **Interior Design** | interiors and furniture; the Premium Home Design Kits |
| **Transportation & Logistics** | the master vehicle library, the academy, licences and certifications, truck parking, and later driving and delivery mechanics and the logistics careers |
| **Fashion & Lifestyle** | clothing, cosmetics and lifestyle; a monetization area that **must not be overlooked** |
| **Gameplay Development** | jobs, levels, XP, skills, events and the economy |
| **Business Development** | business ownership, employees, contracts and finances |
| **Agriculture** | Maple Creek Valley and the farm supply chain (planning only, section 2) |
| **Quality Assurance** | the testing checklist, playtests, phone tests, diagnostics and performance reports |

### Developer testing panel (Proposed 2026-12-17; Needs approval before it is built)

A panel for authorized developers only, in the test copy (Grind Line Test) and Studio, kept apart
from the live game's saved data. It would:
- start any job;
- change a level for a while;
- grant a qualification for a while;
- spawn vehicles and equipment;
- reset assignments;
- try the training modules;
- show each job's time, quality, earnings and XP.

Nothing it does is saved to a player's real progress. Who counts as a developer is set in the
place's configuration, not written in these documents.

### Master inventories and the testing checklist (Confirmed 2026-12-17)

- **Jobs:** the job inventory (one list of every job, its level, pay, XP and equipment), begun with
  the Level 11 proposal.
- **Vehicles:** [VEHICLE_LIBRARY.md](VEHICLE_LIBRARY.md).
- **Tests:** [MASTER_TEST_CHECKLIST.md](../gameplay/MASTER_TEST_CHECKLIST.md). The outstanding phone
  tests (part Q and each building's phone check) and the bicycle diagnostic (Q-B2) stay on it until
  done.
- **Performance:** a cumulative report after each major district
  ([WESTBRIDGE_PERFORMANCE_GUIDE.md](WESTBRIDGE_PERFORMANCE_GUIDE.md)), Motor Row next.

### Working in parallel: integration and saving (Proposed 2026-12-17)

Several sessions share one Studio and one repository. So that no one's work is overwritten:
1. **Each session builds only its own area** (its own folder in the place) and only with builder
   scripts kept in the repository, so anything lost can be rebuilt exactly.
2. **Before changing the place, a session writes a short note** in the shared notes folder: what
   area it is changing, and when it finishes.
3. **Saving the place saves everyone's open changes.** So one session (the integration session)
   saves, after each building session says its work is ready. Each save's version number and what it
   contains (every session's part) go in the commit message and a tag.
4. **The repository:** each session commits only its own files; none stashes, resets or switches
   branches.
5. **After each save**, a quick check that every area is still there (part counts and a checksum of
   each area against its builder).

## 9. Pacing targets (Proposed; planning only)

| Levels | Active play (cumulative) |
|---|---:|
| 1–10 | about 1 hour |
| 11–15 | +2 hours (about 3) |
| 16–20 | +5 hours (about 8) |
| 21–25 | +8 hours (about 16) |
| 26–30 | +12 hours (about 28) |

- About 28 hours of active progression to Level 30.
- Not counted: optional lifestyle, Fitness, social events, home decorating and extra business
  development.
- **Needs approval and real measurements** before any XP threshold is set or the economy is
  rebalanced from these figures.

## 10. Regular XP past a district's cap

- **Built (unchanged in Milestone 7):**
  - jobs keep adding regular XP at Level 10, kept in `TotalXP`;
  - the level stays 10, shown as "Level 10 · MAX";
  - lifetime XP, skill XP, Fitness XP, cash, reputation, achievements and everything owned are all
    kept.
- **Proposed policy (Needs approval before Westbridge progression is built):**
  - XP earned while a district's cap is active could count towards the first level of the next
    district, but never carry a player further;
  - for example, banked XP could take a player to Level 11, but not past it;
  - Levels 12 and up would then need newly earned XP.
- **Why it matters:** today, adding Level 11 by extending `XP_TO_NEXT` would count all banked XP at
  once, and a long-time player could jump several levels.

## 11. Development order (Confirmed)

| Milestone | Scope | Status |
|---|---|---|
| 1 | Maplewood residential development | Built |
| 2 | Streets, businesses and public spaces | Built |
| 3 | Jobs and customer network | Built |
| 4 | Living Maplewood | Built |
| 5 | Shopping, Inventory and professional equipment | Built |
| 5A | Running Club and Fitness | Built |
| 6 | Garage and transportation | Built |
| 7 | Lifestyle, Messages and Level 10 | Approved as development complete (2026-12-12); verification outstanding (player testing guide) |
| 7A | Bicycle cargo and multi-stop deliveries | Development complete and approved (2026-12-13); player verification outstanding ([MILESTONE_7A_PLAN.md](../gameplay/MILESTONE_7A_PLAN.md)) |
| 7B | Phone usability: portrait and landscape | Development complete and approved (2026-12-13), with its three deviations accepted; physical-device verification outstanding ([PHONE_ORIENTATION_PLAN.md](../gameplay/PHONE_ORIENTATION_PLAN.md)) |
| 8 | Social and community: profiles, invitations to community events, group Running Club, Evening Social, leaderboards | Approved 2026-12-13 with home visits deferred to private property and the Park Clean-up removed ([MILESTONE_8_PLAN.md](../gameplay/MILESTONE_8_PLAN.md), [FUTURE_PROPERTY_BACKLOG.md](FUTURE_PROPERTY_BACKLOG.md)); development complete and approved 2026-12-13 (place version 450) with its deviations accepted: People tab, profiles and invitations; Evening Social and running together; Level in the player list, Professional XP for the Friends and Global tabs and the experience-wide weekly Community Board. Studio tests with one and two players passed; published-game, persistence and physical-device checks outstanding ([MILESTONE_8_CLOSEOUT.md](../gameplay/MILESTONE_8_CLOSEOUT.md)) |
| 9 | Professional skills and career foundation | Development complete and approved 2026-12-13 ([MILESTONE_9_CLOSEOUT.md](../gameplay/MILESTONE_9_CLOSEOUT.md)); Studio tests with one and two players passed; published-game, phone and second-player wall checks open: skill levels 1 to 10 (recognition only, extensible past 10), free Training Center courses, permanent certifications, career guidance, a reusable center architecture for Westbridge; advanced assignments deferred to Westbridge. Done: 9.1 skill levels, 9.2 Training Center courses, 9.3 the Certification Office, 9.4 career guidance and the reusable center architecture, 9.5 testing and closeout ([MILESTONE_9_PLAN.md](../gameplay/MILESTONE_9_PLAN.md)) |
| 10 | Economic balancing and retention review | Approved with revisions 2026-12-13 ([MILESTONE_10_PLAN.md](../gameplay/MILESTONE_10_PLAN.md)): measure real play first; the 1,345 XP curve, payouts and prices unchanged; course focus, Featured Skill of the Day and Weekly Goals approved; Welcome Back and Preferred Work to be proposed; the Westbridge economic framework. **Approved as development complete 2026-12-13** ([MILESTONE_10_CLOSEOUT.md](../gameplay/MILESTONE_10_CLOSEOUT.md)): 10.1 analytics and the economy model, 10.2 course focus, 10.3 Featured Skill of the Day, 10.4 Weekly Goals, 10.5 the Westbridge economic framework (`Config/Economy`, no gameplay), the Robux framework and the security review, 10.6 testing (one and two players in Studio passed; the two-player event check is an accepted limitation; published-game and phone checks open). Welcome Back deferred until after Westbridge; Preferred Work approved and built (about 50% of eligible calls, a course first) |
| 11 | **Maplewood Internal Readiness** (was "Launch preparation"): movement validation, streaming, performance, persistence and the district and vehicle architecture, before Westbridge | Approved 2026-12-13. **Closeout approved 2026-12-15** ([MILESTONE_11_CLOSEOUT.md](../gameplay/MILESTONE_11_CLOSEOUT.md)): Server Authority off (movement pull-back, bug B2), new stable Maplewood baseline (place version 527). Phone performance, multiplayer, persistence and shutdown checks are still open |
| 12.1 | **Westbridge Master Blueprint**: planning only, no construction | **Approved 2026-12-15** ([WESTBRIDGE_MASTER_BLUEPRINT.md](WESTBRIDGE_MASTER_BLUEPRINT.md)): north of Maplewood, 1,200 × 940 (subject to greybox testing), skyline moved behind Westbridge, Maple Creek and the bridge, the six districts, Cedarbrook east, the west kept for Belmont and Rosewood Hills, all street names |
| 12.2 | **Westbridge Greybox**: roads, sidewalks, bike lanes, creek, bridge, district boundaries and 30 numbered sites as simple blocks, in the testing copy (Grind Line Test) only | **Approved 2026-12-15** ([WESTBRIDGE_GREYBOX.md](WESTBRIDGE_GREYBOX.md)): layout, Gateway Drive move, Enterprise Center landmark, Bridge Square, Commons Lake and loop, the six moved trees, all names, 1,200 × 940. The 30-site inventory is provisional (each building reviewed in its phase). Phone performance stays open until measured. Streaming test run in Studio 2026-12-15 (Grind Line Test only). On the phone, today's setting A (3,000 / 3,000) beat setting C (400 / 800): about 5–8% less memory, shorter frames, no freezes. **Setting A approved and kept; investigation closed; stand-ins removed; clean greybox saved as Grind Line Test version 20** ([WESTBRIDGE_STREAMING_TEST.md](WESTBRIDGE_STREAMING_TEST.md)) |
| 12.3 | **Westbridge Commons and Commerce Park construction plan**: buildings, interiors, Level 11 work, pay, XP, travel allowances and customer introductions | (The travel allowance was removed on 2026-12-19, and the commercial jobs moved to Level 12.) **Approved with conditions 2026-12-15** ([MILESTONE_12_3_PLAN.md](MILESTONE_12_3_PLAN.md)). Each business gets its own architectural identity. **Produce Distribution is the first commercial benchmark**, with screenshots for your approval before the other commercial buildings. The Commons infrastructure and the benchmark start once the streaming results are accepted. Level 11 economy: XP thresholds and the accumulated-XP rule approved; **$125 per work minute (job pay about $190–500) provisionally approved**, aiming at about 50% more an hour than average Maplewood play; individual payments are final after the real Creator Hub job times ([WESTBRIDGE_EARNINGS_COMPARISON.md](WESTBRIDGE_EARNINGS_COMPARISON.md)). The clothing wholesaler, bicycle parts supplier and printer are kept on new sites 33–35 |
| 12.3a | Westbridge Commons infrastructure | Built (Grind Line Test version 21): lake, cycling loop, event lawn and bandstand, club plaza, paths, planting, crosswalks, Town Hall. Three weeping willows added at the lake after the review (version 24). **Version 25:** the lake reshaped inside the same basin (curved corners, points and coves), reeds and grasses along about 35% of the shore, muted blue-green water with fainter ripples (for review) |
| 12.3b | Westbridge Bridge and entrance | Built (version 22). After the 12.3 review (version 24): the bridge kept as approved; the creek banks planted with purple, white and pink drifts, grasses and rocks; eight willows on the creek's north bank; the bridge median paved in dressed stone; street lamps dark iron, with bronze kept for the bridge alone; smoother, less cracked asphalt; water option 2 with a softer ripple; the Maple Creek Trail sign rebuilt as the **recreational trail-sign standard**. **Version 25 (for review):** the creek reshaped with gentle bends and varying width, grass clusters along about 35% of the banks, trees on both sides with open spaces, a landscaped buffer before Commerce Park, muted blue-green water; the trail curves with the creek; roads in the approved warm charcoal asphalt |
| 12.3c | Commerce Park infrastructure (roads, Service Road, aprons, parking) | Built (version 23); roads widened for trucks; neutral grey aprons and painted accessible stalls after the review. Room for future traffic lights and turning lanes checked and reserved without road rebuilding (UPGRADE_BACKLOG.md) |
| 12.3d | Produce Distribution: the detailed commercial benchmark (exterior, signage, docks, accessible interior, landscaping, pickup area) | **Approved 2026-12-16 as WB Produce** (version 24): architecture, branding (green with the red apple), grey concrete loading area, solid concrete dock face, courier and bicycle pickup entrance, numbered bays, dock seals, signals, safety rails and bollards. The quality benchmark for Commerce Park; **every later business gets its own name, architecture, branding and colours**. **Interior approved 2026-12-16**, then refined: grey industrial concrete floor, printed produce cartons on slatted pallets, the shared forklift and pallet jack (to become operational later, section 6), a hanging RECEPTION sign, and the forklift parked in a marked bay. Aisles, staging lanes and docks checked against the warehouse standard. The Enterprise Center's training annex was reserved as site 16a (section 8); released 2026-12-16 for the Transportation & Logistics Academy (site 36) |
| 12.3f | The other seven Commerce Park buildings | Creek, trail and lake approved 2026-12-16. **Harvest Foods** (site 31, wholesale food distribution) built in versions 26–28 and **approved 2026-12-16** as the quality benchmark: charcoal ribbed-metal warehouse on a red brick base, navy band with a gold keystone, sawtooth roof, two-storey brick office block with will call, four docks (one for cold goods) and a fleet door, freezer and cooler, racking with aisles 13 wide, finished offices upstairs, aisle signs for order picking, 1,595 parts and 26 lights. **Brightwater Linen** (site 32, linen rental, supply and distribution) built in version 29 and **approved as built 2026-12-16**: white precast panels, a silver barrel-vault roof with teal arches and skylights, a loading court with three docks (soiled in, clean out) and a van door, linen racking with aisle signs, a two-storey glass entrance, 1,284 parts and 28 lights. No washing at Brightwater: site 6, the commercial laundry, processes its linen (section 6, "Linen and laundry partnership"). **Star Laundry** (site 6, the commercial laundry processing plant, Brightwater's partner) built in version 30 and **approved and complete 2026-12-16** (approval checks for clearance, clean/soiled separation, the transfer runs and station labels in version 31; the steam approved and culled beyond 300 studs): a buff-brick daylight factory with cobalt steel windows, a clerestory monitor and steam stacks, a red-star brand and a vertical LAUNDRY blade sign; three docks (soiled in, clean out) and a linen transfer door facing Brightwater; a barrier wall between the soiled and clean sides with four pass-through washers, five dryers, a flatwork ironer, folding and packing; a two-storey front office with the drop-off counter; 1,609 parts and 24 lights. **The Copper Spoon Catering Co.** (site 7, an upscale catering company rather than another warehouse): concept approved 2026-12-16 and built in version 32; the architecture, exterior, landscaping, identity and copper roof approved as built, and your refinements made in versions 34–36 and your final corrections in versions 37–38, **approved and complete 2026-12-16** (version 38, tag `checkpoint-12-3-copper-spoon-approved`; the visual quality benchmark for Westbridge's hospitality businesses; the approved place setting at all 14 places, its five tableware models shared for future restaurants, hospitality businesses and event venues; the final corrections: one trial place setting with new generated stemware and cutlery, shown before it is copied; the dinnerware display on separate stands; upholstered conference chairs, a framed screen and menu samples in the meeting room; lockers with doors, neutral flooring, a new table and bench and a compact kitchenette in the staff room. The refinements: the van's livery on both sides, the tasting room's place settings and plated dishes, the event studio's ivory wall and raised cakes, plain and decorated cakes and cupcakes ready for the future baking jobs, the truck turning paths, the meeting room and staff room aisles): an ivory limestone front house under a copper mansard (the tasting room, lobby, event design studio and offices upstairs) and a charcoal-brick kitchen hall (the pastry kitchen with cake and cupcake decorating stations, plating, dispatch, the main kitchen with one cooking island, the dish room, stores and receiving), a covered van court with a catering van in its livery, the terrace, dogwoods, bay trees and herb garden; the accessible parking space moved opposite the entrance; every workstation labelled, with timers on the equipment that runs by itself; 2,435 parts (424 of them the two dogwoods) and 17 lights; the dogwoods and landscaping kept until the district-wide performance pass; the phone test outstanding. **Sawyer Lumber & Building Supply** (site 9, the builders' merchant): concept approved 2026-12-16 (name, branding, Roboto Condensed Bold, colours, architecture, site layout and landscaping), built in version 39, **approved and complete 2026-12-16** (version 40, tag `checkpoint-12-3-sawyer-approved`): a cedar-clad showroom and warehouse on a split-face block base under a slate roof, the timber shed over a one-way drive-through lane for pickups with trailers, two docks in a truck well off the Service Road, the outdoor yard with the landscaping bays; plumbing, electrical, building materials and contractor supplies each with recognizable products, the contractor counter with a reusable Today's Orders whiteboard, the equipment rental counter, pallet racking and staging lanes; your refinement pass (the sign visible from Commerce Way, the box truck level on its pad, the forklift setback at the racks, drywall and insulation stacks, natural heaps with a reddish wood-chip mulch) and final text fixes on the packaging; vehicle, trailer, overhead and forklift clearances checked (the 30- and 35-long box trucks use dock 2); its trade products, loose-material piles, textures and the whiteboard saved as shared assets for the construction, electrical, plumbing, landscaping and property-maintenance work to come (ASSET_LIBRARY.md); 1,865 parts and 15 lights, none casting a shadow; the phone test outstanding. **Lettering draw distances** (approved 2026-12-16) set across Westbridge in version 42: every sign's lettering stops drawing once it's about 2 pixels tall, too small to read, and the business names and big signs keep no limit; 2,767 → 2,627 draw calls across the fixed views, memory unchanged (tag `checkpoint-12-3-sign-distances`). **Lakeside Event Rentals** (site 8, event equipment rental): concept approved 2026-12-17 (pictures 18–19), built in version 43, finished and corrected in versions 45 and 46, **approved as built 2026-12-17** (version 46, tag `checkpoint-12-3-lakeside-approved`): a ribbed warehouse with a plum parapet and a warm-white front block under a marquee canopy; the wedding, celebration and corporate displays, the fabric samples wall, reception, will-call and the upstairs planning studio; three docks, the van door, staging lanes, returns and washing (Brightwater's linen pickup), tent care, repairs and racks; the box truck and van in its livery. Your final corrections: the stair rebuilt with handrails and glass guards, now with the **shared stair builder** for every future building (`Stairs.luau`); softer light on the wedding display and the planning studio; the staged kit moved off the dock plates and the forklift parked clear of the repair bench. Final approval: the front maple at 70% so the whole sign shows from both directions; the wedding display's smooth ivory tablecloth kept and a smooth black added for corporate events and evening celebrations, both saved as the kit's linen options. Its 30 event pieces and 8 complete event setups are saved for every town (ASSET_LIBRARY.md). Texture memory rose 200 → 258 MB (Studio), from the finishing pass's new generated pieces and photographs (recorded; no optimisation pass now); the "Removed invalid attribute" warnings are builder notes only, on the technical cleanup list. Version history: 43 built, 44 not either building session's save, 45 the joint save with the academy, 46 approved. The phone test is outstanding. **Junction Freight & Parcel** (site 10, commercial logistics and warehousing): concept approved for construction 2026-12-17 (pictures 20–21) with operational requirements, **built in version 48 for your review** (tag `checkpoint-12-3-junction`). It is the regional freight and parcel hub: a steel-grey ribbed hub with a red parapet band and a two-storey glass office, a 96-deep truck court with four docks (1–2 inbound, 3–4 outbound) with levelers, bumpers, seals, chocks and signal lights, and separate truck and courier entrances. The ground floor is a distribution hub: the public parcel counter, receiving and inspection, the induction conveyor and sorter, ten destination lanes (Motor Row included, two spare for Cedarbrook, Wellington and Crownridge), high racks, the pallet cross-dock, courier bays A–C, the drivers' check-in, an exception area and a WC. Upstairs are the control room over the sort floor, the manager's office, breakroom, training room, WC and lift, with the shared stair builder. Junction's own fleet is parked in its livery. Checked before and as built: every dock with its neighbours occupied, the strip shared with Sawyer, 23 of 23 forklift movements, and a real character through every route and up the drivers' steps. 2,320 parts and 16 lights, none casting a shadow; its reusable equipment is saved to the asset library. No gameplay. The phone test is outstanding. Found while checking it: Sawyer's, Star Laundry's and Lakeside's truck wells fill with grass in play (MILESTONE_12_3_PLAN.md section 10, decision 9). **Version 49 (2026-12-17), the Westbridge corrections after the phone playtest** (tag `checkpoint-12-3-westbridge-corrections`): street-name signs in Maplewood's style at seven corners and the road end; Gateway Drive's west end finished with a sidewalk, a sign and planting, ready to extend later; Maplewood's sidewalks, road and centre line carried into Westbridge's at the town line, with the lawn level to the line and the pine by the lamp moved to the greenbelt; the floating labels for Maple Creek and Commerce Park put away; concrete, not lawn, in front of every dock (decision 9 resolved in the grass service, no building changed); Junction's targeted correction pass (the courier sign, the monument maple, the control-room door, room signs, charcoal carpet, and the kick strips across its office doorways); and the academy's truck bay lit with high bays (its own session). Draw calls level or lower in every fixed view; Westbridge 23,936 parts and 320 lights, none casting a shadow. The phone check is outstanding (testing checklist Q-W). Each next design shown to you first. Progress per building: the building completion checklist in [MILESTONE_12_3_PLAN.md](MILESTONE_12_3_PLAN.md) (section 8). Performance is measured at each checkpoint with [WESTBRIDGE_PERFORMANCE_GUIDE.md](WESTBRIDGE_PERFORMANCE_GUIDE.md) |
| 12.4 | **Motor Row**: the seven businesses, the Travel Center and the vehicles they need | **Approved in principle 2026-12-17; the seven architectural concepts approved 2026-12-17** with refinements ([MOTOR_ROW_PLAN.md](MOTOR_ROW_PLAN.md) section 9). **The revised site plan (picture 22), the divided truck entrance (picture 24) and the clearance checks approved 2026-12-17**: 7 truck parking lanes and 2 diesel lanes, every lane in and out for every truck, no tandem spaces counted; Commercial Motors with one of each commercial vehicle and every bay checked; the fleet yard reserved (not built); the future junction's signals, the trucks' turning phase and the keep-clear box; the corner's truck apron out to radius 40 and Gateway Drive's eastbound stop line 54 back. **Construction started**, one business at a time, each sent for your review (section 12 has the order). **Version 54: the street works built for your review** (tag `checkpoint-12-4-motor-row-streets`): the old greybox sites set aside, sidewalks on both sides of the Loop's east side, the Travel Center's corner with its red-brown mountable truck apron, the crossing over the Loop with curb ramps, the two stop lines moved, three street-name signs; checked for pedestrians (no gaps or steps on the walking route), trucks and cars (every turn fits; the game's box truck keeps 5.3 from the sidewalk, its pup 2.5) and the look. The street works approved 2026-12-17. **The second crossing, at Commerce Way** (approved 2026-12-17; built, saved with the Travel Center): curb ramps at both ends, the Loop's northbound stop line set back behind it, checked for pedestrians and vans. Found, for your decision: the Commerce Way corner is square and was never checked for trucks; box trucks and tow trucks can't turn right out of Commerce Way there (proposal in section 12). The corrected box truck keeps 5.3 from the sidewalk at the Gateway Drive corner. **The Westbridge Travel Center: built in version 56 (tag `checkpoint-12-4-travel-center`; section 12, step 1), approved 2026-12-18, closed out in version 57**: the site, both fuel canopies, the timber-and-stone lodge with a working interior (the store, the drivers' lounge and laundry, three showers, restrooms, office and stock room, 12 working doors), seven flood poles, the monument, price sign (--.--, no prices), lane board and route signs, three parked sleeper rigs (P1, P2 and P6; the other lanes stay free for players) and a pickup from the vehicle library; 1,678 parts and 15 lights, none casting shadows; eight new realistic store fixtures in the asset store; checked for people on foot (every room and stall) and trucks. Closed out: staff can reach behind every counter, round all the shelves and inside every restroom and shower; the lane board is 16.2 over the lanes (the tallest truck is 13.5); four truck lanes, both diesel lanes and three of the four car pump sides stay free; 23 reusable fixtures, signs and fuel pieces saved to the asset store; the future fuel system recorded (section 6, "Fuel"). **Westbridge Commercial Motors: built in version 58 for your review** (tag `checkpoint-12-4-commercial-motors`; section 12, step 2): one driveway off the Loop, the apron and three 14 × 16 truck bays, four customer spaces with the accessible one, the brick showroom with its glazed corner and navy fascia, the navy steel truck shop, a working interior (the sales floor and lounge, office, accessible restroom, staff room, service and parts counter; the shop's benches, tool chests, column lifts and the light-duty bay's two-post lift), two flood poles, the pylon, and the nine approved commercial vehicles on show in fleet white (the cargo van left out); 1,161 parts and 14 lights, none casting shadows; four new realistic shop props in the asset store; checked: staff reach all 37 workstations and fixtures, nothing raised in the trucks' way, 16.25 clear under the doors (the tallest truck is 13.5), every truck in and out of its bays with the others occupied. **Reviewed 2026-12-18**: the layout, interiors, bays, display arrangement and landscaping approved, performance accepted; **version 59** restyled the showroom in light gray masonry with a slim yellow band under the navy fascia (for final approval), took the greybox's purple lines off the finished frontages, checked the accessible route (the space to the doors works; a fix for the walk past the curb ramp is proposed), recorded the vehicles' colour mix for when the paint masks exist, and set the landscaping standard ([LANDSCAPING_STANDARD.md](LANDSCAPING_STANDARD.md); lighter planting look-alikes investigated, nothing replaced). **Version 59 and the revised exterior approved 2026-12-18: Commercial Motors is architecturally complete.** **Version 61** (2026-12-18, as approved): Commercial Motors' accessible ramp moved into the hatched aisle (the walk to the doors flat, with a level landing); the lighter ornamental grass swapped in at the Travel Center and Commercial Motors, clump for clump (before and after recorded; the landscaping standard now applies to every commercial, residential and public-space development; a lighter boxwood proposed, waiting for your decision on the upload); **the Commerce Way corner rounded to 20**, the crossing moved to z −738, the stop lines set back, the Travel Center's truck exit shortened, checked with the box truck and flatbed tow truck as built (both turns fit, the Travel Center's lanes and parking unchanged, the walk and bicycle lane carried round the curve). **Motor Row Collision & Recovery: built in version 61 for your review** (section 12, step 3): a glass-fronted reception with a flat accessible entrance, three repair bays with 10 × 10 doors, a paint booth, the mixing room, parts store and recovery equipment room, a tow dispatch office, restroom and staff room, a fenced recovery yard with two 13 × 33 tow-truck spaces (two white flatbed tow trucks) and five spaces for damaged cars; 42 workstations named for inspections, diagnostics, repairs, bodywork, painting, towing and recovery (no gameplay); 1,486 parts and 16 lights, none casting shadows; planting 136,242 triangles of its 200,000 budget; checked: the tow trucks in from both directions with one reverse and out forwards, cars into every bay and the booth, wheelchair routes to the reception, the low counter and the restroom, staff reach all 53 workstations and fixtures. **Next: Westbridge Auto Service** (step 4), shown to you first |
| 12.4 onward | Westbridge construction and gameplay, levels 11–20, area by area and level by level | Proposed |
| Later | Cedarbrook development, levels 21–30 | Proposed; numbers set with its plan |
| Final | Integrated testing, optimization, monetization and public launch preparation | Proposed |

**Immediate priorities (Confirmed 2026-12-17), in order:**
1. Confirm the Transportation & Logistics session's status and keep all its work (done
   2026-12-17: the session and all its files are intact).
2. Revise the Motor Row site plan (approved 2026-12-17).
3. Review the existing vehicles and list the vehicles needed now (done 2026-12-17:
   VEHICLE_LIBRARY.md).
4. Revised architectural concepts for your approval (approved 2026-12-17, with refinements).
5. Build Motor Row (started 2026-12-17: the street works in version 54): one business at a time,
   each for your review.
6. The next gameplay priority after Motor Row: prepare Level 11 commercial assignments, using
   Maplewood's mechanics at a larger scale (the job inventory, economy, XP, equipment and
   assignments, for your approval first).
7. Residential development continues alongside.

## 12. Structural launch readiness (Confirmed list; final criteria Need approval)

**The public launch still needs Levels 1–30 structurally complete** (reconfirmed 2026-12-17).

These must be in place, playable and working together before the public launch:
- **Progression:** player progression through Level 30.
- **The world:** three connected (or seamlessly reachable) districts.
- **Work:**
  - residential, commercial and premium assignments;
  - professional skill progression and career development.
- **Transport:**
  - personal and commercial transport;
  - cargo capacity and multi-stop delivery routes.
- **Business:**
  - business ownership, employees and management;
  - business finances and recurring commercial contracts;
  - initial property opportunities.
- **Lifestyle and community:** lifestyle customization, community and Fitness, and achievements.
- **Foundations:** reliable persistence, multiplayer scale and mobile optimization.
- **Security (Confirmed 2026-12-15):** simpler server-side movement validation, in place before higher-value commercial contracts (SECURITY_REVIEW.md section 4). Server Authority stays off.
- **Monetization:** optional monetization.
  - **The monetization principle (Confirmed, Julie, 2026-12-19):** players can progress through
    their careers without spending Robux. Premium purchases mainly offer personalization,
    lifestyle, exclusivity and self-expression.
  - **Today's ceiling is too low:** 135 Robux per player (27 wallpapers at 5) isn't enough for the
    long-term business model. A comprehensive launch proposal is due January 22 (section 14).

**Mandatory pre-launch checklist items** (Julie, 2026-12-19). Each is done by Julie in Creator Hub
or confirmed by Executive Development before the public launch:
- [ ] **Data deletion (right to be forgotten):** register the data store key templates in Creator
  Hub → Data Stores Manager → RTBF Deletion: the main save's `Player_{UserId}` and the per-player
  `User_{UserId}` records (leaderboards, the scooter's referrals). The tool is a Roblox beta.
- [ ] **The scooter's referral banner:** published by Julie one day after the game goes public
  (REFERRAL_SCOOTER_PLAN.md).
- [ ] **Roblox's referral requirements confirmed** shortly before launch, against Roblox's current
  docs: the game's eligibility, how long it must be live, Community Standards, and whether
  first-day joins carry the referrer. **The referral campaign stays switched off until the system
  is eligible and working** (Julie, 2026-12-19). Executive Development and Marketing & Monetization.
- [ ] **Choose the experience to publish (The Grind Line or Grind Line Test), then make the Robux
  developer products in it** (Julie, 2026-12-20: "ok can you put this on the list to do before we
  publish. becasue i dont know if The Grind line or Grind line test will be the main one"). A
  developer product belongs to one experience and can't be deleted, only taken off sale, and Studio
  must have that experience open to create one. Then the ids go into the game, then purchase
  testing; `IconPacks.ROBUX_ON_SALE` goes on only after Julie approves that testing. UI/UX & Phone.
  - **Icon packs:** the five approved products: Neon Nights, Cosmic Dreams and Midnight Carbon at 10
    Robux, Rose Gold Society at 15, Royal Prestige at 20 ([ICON_PACKS.md](../gameplay/ICON_PACKS.md)).
    The four new Robux packs (Holo Wave, Moonlight Club, Heritage Club, Emerald Empire): Julie,
    2026-12-20, "Not yet" to creating their products; they join this list only when she approves them.
  - **Wallpapers:** the 27 Robux wallpaper products already exist in The Grind Line, at 10 Robux and
    on sale ([WALLPAPER_PROMPTS.md](../gameplay/WALLPAPER_PROMPTS.md)). If Grind Line Test becomes
    the published one, all 27 are made again there, with new ids in Config/Wallpapers, and the old
    ones are taken off sale.
  - Until then the Robux icon packs show "coming soon" (ca5c1e9), so testing is unaffected.

**Added by Executive Development (2026-12-20):**
- [ ] **Remove the owner-only test entry to the shut homes** (Residential), built so Julie can walk townhome 1 and flat A2 on her phone for her accessibility check. It works only on Grind Line Test and only for the game's owner; it comes out before launch.
  - Remove `src/client/Controllers/HomeTestEntry.luau` and its line in `src/client/init.client.luau`
    (`"HomeTestEntry",` in CONTROLLER_ORDER, after `"HomeController"`), main 9bcb2e5. Nothing
    else uses it: no remote, saved data or server code.
  - Since 12z2 (2026-12-21) it also comes on for a listed tester, which it reads from
    TesterController's "TesterSaves" panel (PlayerGui). That read lives only in HomeTestEntry, so
    both go together: removing the file removes the read. TesterController and TesterSaveService
    stay as they are (the test saves are a separate item).

**Proposed additions (Marketing & Monetization, 2026-12-19; for Julie's confirmation):**
- [ ] **Who can see the game: Julie chooses the route by January 22.**
  - **Checked against Roblox's Creator Hub docs by Executive Development, 2026-12-19:**
    "Publish games and places", "Content ratings", "Kids and Select".
  - **The short answer at publishing:** answering only "no age-restricted content" gives the
    rating **Content May Vary**. The game is then open **only to age-checked players aged 16+**.
  - **To reach players under 16** (Select is ages 9–15, Kids ages 5–8):
    - the full Content Ratings Questionnaire, for a Minimal, Mild or Moderate (9+) rating. It takes
      15 minutes to an hour;
    - on Julie's account: good standing, an age check (government ID if 18+) and 2-step
      verification;
    - **either** Roblox Premium or Plus held for 2 consecutive months, **or** a one-time
      refundable fee of 1,000 Robux per game (refunded once the game keeps 25 highly engaged
      players for 60 days; another section says 90 days);
    - **Roblox's evaluation:** a trial open to age-checked players 16+ only, until 100 unique plays
      by highly engaged players within 60 days, plus a safety review. Progress shows in Creator Hub
      → the game → Publish Settings → Manage Audience.
  - **What it means:** even with everything in place, **players under 16 can't join on launch
    day.** They can join only after the evaluation. The Premium route needs 2 months' lead time.
  - The fee is a Robux payment, so Julie makes it herself.
- [ ] **Store assets uploaded at least 2 days before launch:** moderation can take up to 48 hours.
- [ ] **An Opening Day Experience Event,** with off-platform featuring requested 7 days ahead.
- [ ] **A real purchase check on launch day,** with QA, and the first real invite and referral.

Not every possible business, vehicle, property or cosmetic is needed: complete, reusable systems
with enough content to show the progression. Final content counts, monetization and launch
acceptance criteria will be approved separately.

## 13. The January 8 private playtest, Levels 1–30: dependencies and schedule risks (History: superseded 2026-12-19)

> **History.** On 2026-12-19 Julie replaced the dated plan with completion-based milestones, and
> January 8 is no longer a hard deadline. The current direction, decisions and work list are in
> section 0. The dates below are kept only as a record; nothing waits for them.

**The date stays January 8, 2027** (Julie, 2026-12-18). It's a private playtest of Levels 1–30 on
Grind Line Test. On December 18 that left 21 days. Department 12 (UI/UX & Phone) found
dependencies between departments that threaten it. Its fallback plan protects the phone: every app
keeps working as it does for Levels 1–10 if no new content arrives. As Julie put it, it "cannot
compensate for missing gameplay content."

### Who is working (2026-12-18)

| Department | Session | Focus now |
|---|---|---|
| Executive Development | Yes (the Motor Row session) | Motor Row done; this roadmap; coordinated saves; the Grind Line Test publication |
| World Development | **Started 2026-12-18** | From December 19: the Enterprise Center, downtown, the business district and the remaining public spaces |
| Gameplay Development | **Started 2026-12-18** | From December 19: implementing Level 11 |
| Residential Development | **Started 2026-12-18** | Westbridge's homes; the Home app's data |
| Transportation & Logistics | Yes | The vehicle library: our own sedan and SUV, the red day cab; the academy |
| Fashion & Lifestyle | Yes | 22 clothing items for January 8; the blazer trial |
| UI/UX & Phone (12) | Yes | The nine apps ready for Levels 11–30 (December 22 to 31) |
| Business Development | **No** | Co-owns Westbridge's customers (Contacts) and business ownership (Level 15 on) |
| Quality Assurance | **No** | The testing checklist, phone tests and playtests |
| Interior Design | **No** | Interiors for homes |

Each new department writes its status, its outstanding Level 11–30 deliverables, what it needs
from the others and its dates in the shared notes. They're summarized under "Department
reports" below once they arrive.

### The dependencies (from Department 12's list, PHONE_LEVEL_11_30_DATA.md)

| What | Owner → for | Needed by | Where it stands |
|---|---|---|---|
| D1 Districts: Westbridge's places, area and order, for the phone's Maps and status bar | World Development → Department 12 | **Dec 26** | **World Development: ready Dec 22.** Westbridge's four Maps places for Julie on Dec 21; Cedarbrook hidden until built |
| D4 Homes: each home's type and district, for the Home app | Residential Development → Department 12 | **Dec 25** | **Residential: ready Dec 20.** It covers the studio, the only home for January 8 |
| D5 Messages: shop paths for Directions; Wallet and Home buttons | Gameplay Development (World Development for the shops) → Department 12 | **Dec 26** | **Gameplay's fields Dec 20; World's shop paths Dec 24.** World adds one named marker at each business's door (a short Studio slot, Dec 23), because the counters' markers all share one name |
| D2 The call: travel allowance and new-customer bonus on the call card | Gameplay Development → Department 12 | **Dec 28** | **Gameplay: fields Dec 22.** Travel ($6 per 100 studs) was approved 2026-12-15; pay is provisional; **the bonus needs Julie's approval (Dec 23)** |
| D3 Credentials | Gameplay Development (shape confirmed 2026-12-18); Transportation & Logistics | No date | Gameplay recommends none for January 8. Ships with no entries by design; they come with the academy's courses, whose **design needs Julie's approval** |
| L3 Contacts: Westbridge customers | Gameplay Development; Business Development | Content by about Dec 30 | **Gameplay: Dec 30**, for about 9 Westbridge customers. Names approved (2026-12-19). **Portraits done:** the 11 are cast from Julie's library (CUSTOMER_PORTRAIT_REGISTER.md) |
| L4 Garage: owning cars and trucks | Transportation & Logistics | Phone ready Dec 22 | Only the bicycle can be owned. **Prices, levels, buying and the next driving phase need Julie's approval** |
| L7 Inventory: the Commercial equipment tier | Gameplay Development | Phone ready Dec 31 | Gameplay recommends **no Commercial tier for January 8** (Julie to confirm by Dec 26) |
| Level 11 itself: jobs, the level cap above 10 | Gameplay Development | Before any Westbridge play | **Level 11 complete Dec 30; Level 12 Jan 2**, capped at 12 for the playtest. Needs Julie's job list and names by Dec 21, and World Development's Westbridge district entry by Dec 22 |
| The job spots in Westbridge's buildings | Gameplay Development's list (Dec 21) → World Development marks them (Dec 23–24) | Dec 24 | Each link waits on the one before |
| Westbridge's streets for the homes | World Development → Residential Development | Dec 26 | Only if the homes go in (Julie, Dec 23) |
| A way for playtesters to reach Level 11 | Gameplay Development | Dec 23 | Grind Line Test keeps its own saves, so testers start at Level 1, about 2 hours 20 minutes from Westbridge. **A tester-only shortcut needs Julie's OK (Dec 22)** |
| Field names on the phone's side | Any owner → Department 12 (through Executive Development) | **Jan 3** | Open |

### Key dates

| Date | What |
|---|---|
| Dec 19 | Gameplay sends Julie the Level 11 job inventory; World Development starts the Enterprise Center |
| Dec 20 | **Julie: the January 8 scope**, the Enterprise Center's name and concept, the D4 fields. D4 and D5's fields in |
| Dec 21 | **Julie's first approval batch:** the Level 11 jobs, Westbridge customers' names and introductions, the Maps places. Gameplay's job-spot list to World Development |
| Dec 22 | **Julie:** the tester shortcut, movement validation's timing, the 35 properties; phone readings from this publication. D1 and D2 in; Westbridge's district entry; Garage ready on the phone; Cedarbrook blueprint and Residential plan sent for review |
| Dec 23 | **Julie:** the new-customer bonus, the Cedarbrook blueprint, the Westbridge homes plan and whether they're in, buying and moving kept out. Job spots and door markers in (Studio) |
| Dec 24 | **Julie:** who builds interiors. World's shop paths in |
| Dec 24–26 | Holidays: code only, no playtests or reviews on Dec 24–25 |
| Dec 26–27 | **Julie:** Downtown's businesses, the Commercial tier (confirm none), walkers and traffic, the portraits, the Business District's outer walls. Enterprise Center finished; Bridge Square and Market Street; homes' outsides begin |
| Dec 28–29 | **Julie:** the Level 12 job list, the final pay. Restaurant row; the shops and bank |
| Dec 30 | Level 11 complete; Westbridge customers in; one-player test. Cedarbrook greybox |
| Dec 31–Jan 1 | Holidays: Level 12 code only |
| Jan 2 | Level 12 complete; unbuilt sites tidied (**Julie: how they look**); the last phone readings of building |
| **Jan 3** | **Building stops** (world and homes). Final pay in. Field names frozen. Final performance report |
| Jan 4 | Two-player test (Julie presses Start); fixes |
| **Proposed:** Jan 5 | Content freeze: one coordinated save; QA's full checklist and a phone pass |
| **Proposed:** Jan 6 | The release candidate published to Grind Line Test; Jan 7 for fixes only |
| Jan 8 | The private playtest |

### Schedule risks besides Department 12's (Executive Development, 2026-12-18)

1. **Levels 11–30 have almost no gameplay yet.** Westbridge has its buildings and workstations,
   but no Level 11 job exists, the level cap is 10, and Cedarbrook (Levels 21–30) has no
   buildings at all. Twenty levels of jobs, customers and unlocks in 21 days isn't realistic.
   **Julie's decision is needed by December 20**, the earliest date any department needs it.
   Executive Development first proposed Levels 11–15. **The department reports show 11–12 is what's
   realistic**, and Executive Development now recommends it (see "The recommended scope" below).
   Level 13 needs vehicle buying, Level 14 the Enterprise Center's courses, and Level 15 the
   business system, whose department has no session. No placeholder content either way.
2. **Approvals are the bottleneck.** About ten decisions sit with Julie before content can go in:
   - pay and the new-customer bonus;
   - Westbridge customers' names and portraits;
   - the Commercial tier;
   - the academy's courses;
   - vehicle prices and buying, and the next driving phase;
   - Westbridge's homes;
   - the Enterprise Center concept;
   - the sedan and SUV pictures.

   **Proposed:** one approval batch every second day, each department sending its items to
   Executive Development to put together.
3. **Holidays.** December 24–26 and December 31–January 1 fall inside the window. Approvals and
   playtests on those days need planning.
4. **One Studio for every department.** Saves are coordinated one at a time, and a playtest stops
   everyone's building. With six or seven departments building, Studio time becomes scarce.
   **Proposed:** a daily integration save at a fixed time; builder scripts in the repository, as
   now; playtests booked in the shared notes.
5. **Phones.** Westbridge is heavy, and every Commerce Park and Motor Row building's check on a
   physical phone is still outstanding. The Enterprise Center, downtown and the homes add more.
   **The integrated mobile playtest after this publication** should run soon, to find limits
   before more is built. The lighter boxwood is still waiting to be imported.
6. **Security before higher-value contracts.** The simpler server-side movement validation is
   required before higher-value commercial contracts (SECURITY_REVIEW.md). Gameplay Development
   recommends doing it after the private playtest and before Level 11 reaches the live game, since
   Grind Line Test is private (**Julie: by December 22**).
7. **Saved progress past Level 10.** Raising the cap touches every player's saved XP and level.
   This needs a test on Grind Line Test's data before the playtest (QA).
8. **No sessions for QA, Business Development or Interior Design.**
   - QA is needed for the January 5 checklist pass and the mobile playtests.
   - Business Development co-owns Westbridge's customers.

   **Proposed:** start QA now for the mobile playtest; start Business Development once Julie
   decides the scope.
9. **Fashion's blazer trial** (one day, one test upload) waits for Julie's Part R checks, which
   come after this Grind Line Test publication. The ten optimized meshes are already in (version
   80). The six pilot items in the 22-item scope depend on how the trial goes.

### Department reports

Received 2026-12-18. The full reports are in the shared notes folder (`dept-status-world.md`,
`dept-status-gameplay.md`, `dept-status-residential.md`). None of them changed the place or the
repository.

| Department | Built and approved | Proposed for January 8 | After January 8 |
|---|---|---|---|
| **World Development** | Westbridge: 3 of 6 areas (the Commons and bridge, Commerce Park and the academy, Motor Row). Downtown, the Business District and Westbridge Residential are greybox. Cedarbrook: reserved land only | D1 (Dec 22), the shop paths (Dec 24) and the job spots. The Enterprise Center (Dec 26). Downtown's core: Bridge Square, Market Street, Restaurant row, the shops and bank (Dec 26–29). The Business District's first premises, as outer walls with one fitted unit (Jan 2, **at risk**). Cedarbrook's blueprint (Dec 22) and a greybox reached by the Eastgate Connector (Dec 30). Unbuilt sites tidied (Jan 2) | Cedarbrook's construction (a first area about Jan 20), the office towers, the hotel and the rest of the Business District (Jan 9–16), Westbridge Residential's surroundings, walkers and traffic |
| **Gameplay Development** | Levels 1–10 (testing still open: real pacing, saving when published, two players, phones). For Level 11, approved so far: the XP thresholds, banked XP, the travel allowance and the introductions' order | **Levels 11 and 12**: about 12 Level 11 job types and 4 bigger Level 12 jobs, for about 9 Westbridge customers, on foot or by bicycle, in Commerce Park, the Commons and part of Motor Row. The cap at Level 12 for the playtest. D5's fields (Dec 20), D2's (Dec 22). A tester-only level shortcut, if approved | Levels 13–30: vehicle buying, courses and credentials, the Commercial tier, businesses and employees, Cedarbrook's jobs |
| **Residential Development** | Maplewood's 12 homes (8 houses, 4 flats): 11 lived in by customers, plus the player's studio. Westbridge Residential: greybox (16 townhomes, 9 small homes, 2 apartment blocks) | D4 (Dec 20). Finished outsides for the townhomes and small homes, with gardens and closed doors, nothing for sale (Dec 26–Jan 2), **only if** Julie approves the plan by Dec 23 | Interiors (Jan 11–29), buying and moving (plan Jan 3; built Jan 11–22 after approval), Cedarbrook's homes (February) |

### The recommended scope for January 8 (for Julie's decision by December 20)

From the three reports, Executive Development recommends:
1. **Gameplay:** Levels 1–10 as today, and **Levels 11 and 12** in Westbridge, capped at 12, with a
   tester-only shortcut to start at Level 10 or 11. No Commercial tier, credentials, vehicle
   buying, businesses or employees yet.
2. **The world:** Westbridge's three built areas, plus the Enterprise Center and Downtown's core,
   and the Business District's first premises if time allows. **Cedarbrook:** an approved blueprint
   and a greybox only. Unbuilt sites shown as plain lawn behind finished streets.
3. **Homes:** the studio in the Home app (D4). Westbridge's townhome and small-home outsides only if
   the plan is approved by December 23. No buying, moving or interiors.
4. **The phone:** every app ready for Levels 11–30, showing what the departments add (Department
   12's plan).

**What this means for the Level 30 launch** (section 12): Levels 13–30 and Cedarbrook become the
work for January and February, after the playtest. The launch date isn't set, so nothing is moved.

### Julie's decisions, in date order (from all departments)

| Needed by | Decision | Department's recommendation |
|---|---|---|
| **Dec 20** | The January 8 scope (above) | As recommended above |
| **Dec 20** | The Enterprise Center's name and concept | Keep "Westbridge Enterprise Center" |
| **Dec 20** | Three changes the Enterprise Center needs (ENTERPRISE_CENTER_PLAN.md): a turning circle at the boulevard's end; the future hotel's west wall moved from x 60 to x 72; registration and licensing at the Center, with site 25 keeping the business bank and co-working | World Development: approve all three |
| **Dec 20** | ~~Publish the freeze build to Grind Line Test on January 5, not January 6~~ **Moot (2026-12-19):** the freeze build goes to Grind Line Test as soon as its Studio checks pass (MOBILE_PLAYTEST_V86.md, d7d609a) | — |
| **Dec 20** | **The Grind Line Test publications before January 8** (Executive Development's proposal, 2026-12-19). Julie publishes each one from Studio after the usual checks: **Dec 31**, Level 11 on her phone, after the Dec 30 test; **Jan 3, evening**, once building stops, because Department 12's P12.2 device tests on her phone (Jan 4–5) need both its sessions' work published by the morning of Jan 4, and Studio progress no longer reaches her phone save from Dec 21; **Jan 5**, the freeze build with the fixes. **At the first one that carries the new save format (version 6; Dec 31 if approved, otherwise Jan 5), Executive Development runs QA's save-move check** (MOBILE_PLAYTEST_V86.md): Julie's version 86 phone tests come before it; Julie writes down her level, XP, cash, stars and what she owns; Executive Development notes the last version anyone can roll back to; the old servers are shut down when it's published; on her first join she checks everything matches, nothing is doubled and XP past Level 10 counts toward Level 11, before any other phone test | All three |
| **Dec 20** | D4: the homes' type and district fields | Approve as proposed |
| **Dec 21** | The Level 11 job inventory (sent Dec 19) | The deliveries, 3–4 service jobs, event setup, the Spa's car wash |
| **Dec 21** | About 9 Westbridge customers' names, and the introductions' wording | Plain business names, one contact each |
| **Dec 21** | Westbridge's four Maps places | As proposed; Cedarbrook hidden until built |
| **Dec 22** | How playtesters reach Level 11 | A tester-only shortcut, never touching real progress |
| **Dec 22** | Movement validation's timing | After the private playtest, before Level 11 goes live |
| **Dec 22** | What the "35 purchasable properties" are | Residential's plan (WESTBRIDGE_RESIDENTIAL_PLAN.md, 3f2787f): Westbridge Residential's 16 townhomes, 10 flats in two apartment blocks and 9 small homes |
| **Dec 22** | Phone readings after this publication: Motor Row, Commerce Park, the town line | Needed before Downtown's size is set |
| **Dec 22** | Import the lighter boxwood (File → Import 3D) | Now, so Downtown is planted with it |
| **Dec 22** | Final looks: Economy Motors, Auto Service, Junction, Town Hall (Premier is approved) | Not blocking |
| **Dec 23** | The new-customer bonus ($50 and 25 XP, once per customer) | Approve as proposed |
| **Dec 23** | The Cedarbrook blueprint; Maplewood's east tree line | Approve the blueprint; leave Maplewood's edge as it is |
| **Dec 23** | The Westbridge homes plan, and whether their outsides go in for January 8 | Residential's plan (3f2787f), with three pictures and eight decisions. The homes are bigger than the greybox (townhomes 19 × 30 on three storeys, small homes 32 × 24 on two), so they're bigger inside than the studio |
| **Dec 23** | Keep buying and moving homes out of January 8 | Yes |
| **Dec 24** | Who builds interiors: start Interior Design, or give the standard to Residential | — |
| **Dec 26** | Downtown's restaurants, shops and bank: names and identities | — |
| **Dec 26** | The Commercial tier for January 8 | Not for January 8 |
| **Dec 26** | Westbridge walkers and traffic | Defer |
| **Dec 27** | 9 new customer portraits | **Settled 2026-12-19:** cast from Julie's photorealistic library (CUSTOMER_PORTRAIT_REGISTER.md) |
| **Dec 27** | The Business District: outer walls now, or wait for Business Development | Outer walls now |
| **Dec 27** | The new sedan and SUV (Transportation & Logistics' pictures) | — |
| **Dec 28** | The Level 12 job list | Multi-stop routes, event tear-down, parcel rounds |
| **Dec 29** | Final pay per job | Send the job-time screenshot, or play on the model's numbers, marked provisional |
| **Jan 2** | How unbuilt sites look | Hide the labels and films; plain lawn behind finished streets |
| After | The housing plan (Jan 3); Cedarbrook's homes (by Jan 8); a streaming re-test (Jan 9) | — |

**Proposed (Executive Development):** to keep this manageable, Executive Development sends these as
**one approval batch each on December 20, 21, 23 and 27**, each with the pictures and one
recommendation per item.

### Further risks from the reports

- **The build time only just fits.** Gameplay needs 13–15 working days, and there are 13 from
  December 19 to January 4. This holds only if the December 20–23 approvals come on time: each
  day's delay costs about a day of Level 12. Residential's outsides lose a day for each day past
  December 26.
- **Studio slots, December 21 to January 4:**
  - World Development needs about 8;
  - Gameplay needs Dec 23, Dec 28 if necessary, Dec 30 and Jan 3–4;
  - Residential needs Dec 26 to Jan 2;
  - Transportation & Logistics needs one straight after this publication.

  Executive Development books them in `next-coordinated-save.md`. Code is written and tested off
  Studio first. **The order was confirmed on 2026-12-19:** one session in Studio at a time, turns
  claimed on one line in that note, playtests at the end of a turn, one coordinated save a day.
- **Phones:** not measured since December 17, before Junction and all of Motor Row (about 12,500
  more parts). With streaming at 3,000, every phone keeps all of Westbridge loaded. If memory
  passes about 1,200 MB, Downtown gets smaller (Julie's call). Readings are needed from this
  publication by December 22.
- **The Level 11 chain:** the job list, then the spots, then D1 and D5, then the playtest. Each
  link waits on the one before.
- **Interiors and the Business District have no owner** (no Interior Design or Business
  Development session).
- **`Config/Lifestyle` is shared** by Residential (homes) and Fashion (clothing). They take turns,
  and the disk copy is checked against Studio after each edit (December 19–20).
- **Unbuilt areas in the playtest:** greybox blocks and floating labels. Julie decides how they
  look by January 2.
- **The homes' part budget (Residential, 2026-12-19):**
  - the 35 homes add about 16,000 parts to Westbridge;
  - each home type is measured as soon as it's built (December 27, 29 and 31);
  - the apartment blocks are built last, so they can stay greybox for January 8 if the phone
    readings run high.
- **The save-version step (Gameplay, 2026-12-19):**
  - the level cap moves saves to a new data version on December 21;
  - Studio playtests share Grind Line Test's data store, so Julie's own save moves too;
  - version 86 then won't load it (safely: nothing is lost) until the next Grind Line Test
    publication;
  - **Resolved the same day:** from December 21, Studio uses its own copy of each save
    (`Studio_Player_<id>`, filled read-only from the real one), so Julie's phone save stays on
    version 5 until a version-6 build is published. It also stops Studio's SetLevel and Reset
    overwriting her real save. About half a day of Gameplay's, absorbed. **The effect for every
    department:** Studio progress no longer reaches Julie's phone save.

### Immediate focus (Julie, 2026-12-19)

In this order:
1. Level 11 gameplay development (Gameplay).
2. Version 86's publication to Grind Line Test, after the approved publication checks (Julie
   publishes; Executive Development coordinates).
3. The sedan and SUV (Transportation & Logistics).
4. The Enterprise Center's construction (World Development).
5. Residential development (Residential Development): **Westbridge Residential's homes**, which
   Julie confirmed on 2026-12-19 (she first wrote "Maplewood residential development"). That's
   Residential's current plan: the townhomes, small homes and apartment blocks on sites 27–29.
6. The outstanding Westbridge QA corrections from Julie's playtesting (below; World Development).

The scooter is planned, with no more discussion before January 9 unless a critical dependency
comes up (section 14).

### Level 11: consolidated status (Executive Development, 2026-12-19)

**Where it stands:**
- Levels 1–10 are built and approved.
- For Level 11, Julie has approved:
  - the XP to reach Levels 11 and 12 (1,400 and 1,800);
  - the banked-XP rule;
  - the travel allowance ($6 per 100 studs);
  - the introductions' order.
- Gameplay's job list, `docs/gameplay/LEVEL_11_JOB_INVENTORY.md` (commit 5954cc9), waits for
  Julie's review.
- Nothing is built yet. `Levels.MAX_LEVEL` is still 10.

**The proposal (Gameplay):**
- **Jobs:** 15 job types for 11 new Westbridge customers, on foot or by bicycle, with no new
  equipment.
  - Ten deliveries and event setup, from the 12.3 plan.
  - Five new commercial service jobs.
  - If time runs short, jobs 13–15 go first.
- **Pay:** each job pays $250–$565 including travel. That's provisional, at $125 a minute of
  work, until the real job times are in.
- **Where:** Commerce Park, the Commons, Town Hall and two Motor Row lots (the Travel Center and the
  Spa).
- **Westbridge opens at Level 11** with a welcome from Mr. Collins, then introductions from the
  existing customers.
- **The cap moves to Level 12 for the playtest,** with about four longer delivery rounds at Level
  12.
- **A tester-only shortcut** so playtesters don't need 2 hours 20 minutes to reach Level 11.

**Julie's decisions for Level 11:**

| By | Decision | Recommendation |
|---|---|---|
| Dec 20 | The January 8 scope: Levels 11–12 | Yes |
| Dec 21 | The 15 jobs; the 11 customers' names and roles; the introductions' wording; what waits until after January 8 | As proposed |
| Dec 21 | How travel reads: the delivery leg paid as work time, as in the 12.3 pay table, not twice | As proposed |
| Dec 22 | A tester-only level shortcut in Grind Line Test | Yes |
| Dec 22 | Movement validation after the playtest, before Level 11 goes live | Yes |
| Dec 23 | The new-customer bonus ($50 and 25 XP, once per customer) | Yes |
| Dec 27 | 9 new customer portraits (Parker and Sullivan cover two) | **Settled 2026-12-19:** all 11 cast from Julie's library |
| Dec 28 | The Level 12 job list | Multi-stop rounds, event tear-down |
| Dec 29 | Final pay: a screenshot of Creator Hub's job-time dashboard, or the model's numbers marked provisional | The screenshot |

**What it depends on:**
- **Julie publishing version 86.** Studio is on hold until then, and Gameplay's Studio turns start
  the day after (Dec 20, 21, 22, 23). Code is written and tested off Studio meanwhile. Every day
  the publication waits pushes those turns.
- **World Development:** Westbridge's district entry (D1), so its customers can call, by
  December 22.
- **Department 12:**
  - the call card's travel and bonus lines (D2, Gameplay's fields by Dec 22);
  - Messages (D5, Dec 20);
  - Contacts (L3), ready Dec 30–31.
- **Business Development** co-owns the customers but has no session. Gameplay's draft waits for
  it, and Julie's approval stands in meanwhile.
- **Not needed:** vehicles, the Commercial tier, credentials or the Enterprise Center (it opens
  after Level 14 is approved).

**When it's playable:**
- **Dec 23:** the job markers placed, and a first one-player check in Studio.
- **Dec 30:** Level 11 complete, with its Westbridge customers in, and a one-player Studio test.
- **Jan 2:** Level 12 complete.
- **Jan 3–4:** a one-player test of Levels 10–12, then a two-player test.
- **Jan 5:** the content freeze. Its build goes to Grind Line Test on January 5 or 6, so Julie can
  play it on her phone before January 8.
- **Proposed (Executive Development):** a private Grind Line Test publication on **December 31**,
  after the December 30 test, so Julie plays Level 11 on her phone a week before the playtest. It
  would follow the same publication checks as version 86.

**Gameplay's update (2026-12-19, evening):**
- **The code starts today:** no Level 11 code had started before. The level cap and banked XP
  begin off Studio, in Gameplay's own git worktree (branch `gameplay/level11`, outside the shared
  checkout, so Rojo never sees it). Its 294 tests pass there. At each Studio turn the changed files
  are copied into `src/`, checked disk = Studio and committed with explicit paths.
- **First pieces:** D5 (Messages) for December 20, the level cap and banked XP for December 21, D2
  (Calls) for December 22.
- **The dates hold** (Level 11 Dec 30, Level 12 Jan 2) if Julie approves the inventory on Dec 21,
  D1 arrives Dec 22 and the portraits arrive Dec 27.
- **The pace (the approved model):**
  - Level 10 to 11 (1,400 XP): Maplewood work at about $4,660 an hour, roughly 45–60 minutes;
  - Level 11 to 12 (1,800 XP): about $7,240 an hour, **about 40 minutes** (tips give no XP). The
    plan's 35–45 minutes is intended (approved December 15);
  - **a fresh tester needs about 78 minutes to Level 10, then about 1 hour 40 minutes more to
    Level 12.** That's why the tester shortcut (December 22) matters.
- **Portraits, settled (2026-12-19):** Julie's photorealistic library is the standard. All 11
  contacts are cast from it (CUSTOMER_PORTRAIT_REGISTER.md); Ms. Laurent becomes Ms. Moretti
  and Ms. Sullivan becomes Ms. Vasquez, to match Julie's characters. Executive Development
  uploads them and gives Gameplay the image ids.
- **Gameplay's own work, planned:** JobService looks only in Maplewood's fixed job folders today,
  and has to find Westbridge's job sites too.

**Schedule margin:** Gameplay needs 13–15 working days, and there are 13 before January 4. It only
fits if the December 20–23 approvals come on time: each day's delay costs about a day of Level 12.

### Westbridge QA corrections from Julie's playtesting (assigned to World Development, 2026-12-19)

These are outstanding items from Julie's earlier Westbridge playtesting, not a new district
expansion. They fit around the remaining Westbridge construction. Julie's requirements:

**Q-T1. Maple Creek Trail: tree placement** (built by `Entrance.luau`, sections Creek and Trail):
- the trees are too close to the riding and walking path: move them farther back from the trail;
- keep branches and foliage out of the riding path;
- stop trees blocking the player's camera while cycling or walking;
- check trunks, branches and collision geometry along the entire trail;
- keep the natural, landscaped greenway look;
- **reposition the existing trees rather than removing them** (Julie's approval, 2026-12-19, to
  move these trees; tree-line shadows stay on);
- test the whole trail on the bicycle in both directions.

**Q-T2. Maple Creek bridges, three of them:**
- **Bridge 1:** near the beginning of the trail.
- **Bridge 2:** about halfway along, connecting to the developed side of Westbridge.
- **Bridge 3:** near the far end.

Each bridge:
- **Use and size:**
  - for pedestrians, bicycles and electric kick scooters;
  - no motor vehicles other than permitted personal mobility vehicles;
  - wide enough for players going both ways;
  - smooth, step-free approaches.
- **Look:**
  - suitable railings and realistic structural supports;
  - styled like Westbridge's landscaped recreational areas;
  - keeps Maple Creek's natural look;
  - optimized, mobile-friendly assets.
- **Connections:**
  - joins sidewalks or bicycle paths directly on both sides;
  - never ends in grass without a connecting path.

**Q-T3. Trail connectivity:**
- review the whole trail and its connections to Westbridge;
- players can reach it easily from the surrounding neighbourhoods, the commercial areas and the
  Commons cycling loop;
- it should feel like a useful transport and recreation route, not an isolated path.

The backlog's proposed "Creek Link" from the trail to the Commons Loop (UPGRADE_BACKLOG.md) is
part of this review.

**Q-T4. Star Laundry: walking clearance.** Check that players can walk comfortably through Star
Laundry, and fix what's too tight:
- walkways;
- doors;
- between machines and staging.

This reopens one warehouse item that was otherwise closed until the job mechanics come; Julie
listed it on 2026-12-19. The closest recorded findings are checklist Q-F5 (the pallet jack's and
forklift's routes keep 0.30–0.90) and WAREHOUSE_CORRECTIONS.md's people routes.

**The approval process for the bridges and connections (Julie's):** before building, World
Development sends Julie:
- an overhead map with the three bridge locations;
- the proposed bridge designs;
- the path connections on both sides of each bridge;
- any landscaping adjustments;
- the estimated performance impact.

Once she approves, World builds them, then walks and cycles the trail and bridges in playtests.
The tree moves (Q-T1) and Star Laundry (Q-T4) don't need that step: Julie has already asked for
them. Pictures before and after go to her.

**Scheduling (Executive Development's proposal; World Development to confirm):**
- **Q-T1 and Q-T4:** World's first free Studio turn after the publication and T&L's slot, before
  the Enterprise Center on December 22. Otherwise December 24, with the Directions markers.
- **The bridge proposal (Q-T2 and Q-T3):** in Julie's December 23 batch.
- **The bridges' construction:** December 31 – January 1, in World's turns beside Residential.
- **The playtests:** on foot and by bicycle, before building stops on January 3.

### More corrections from Julie's phone playtest (2026-12-19)

**The rules (Julie's):**
- a targeted correction pass on the existing world, **not a wholesale rebuild**;
- keep the established architecture, branding, gameplay systems and player progression;
- keep pedestrian and bicycle routes clear;
- each department reports its changes, test results and unresolved issues.

**Three of these are on Level 11's path:** Town Hall (Mrs. Bennett), the Auto Spa (Mr. Delgado)
and Star Laundry (Mrs. Chen, Q-T4). The bicycle (Q-T6) is too: Level 11 is played on foot or by
bike. They come first.

**Q-T5. Town Hall** (World Development):
- **Lighting:**
  - better interior lighting in reception, municipal services, records and the corridors between;
  - balanced, welcoming daytime light;
  - **the world's lighting stays as it is:** no Lighting changes. New lights stay within the
    16-light budget, none casting shadows. The builder (`TownHall.luau`) has no lights today.
- **Signs:**
  - move the directional sign that blocks the door behind the Town Hall sign;
  - mount the reception sign properly.
- **Doors:** check the doors work and nothing blocks people walking in.

**Q-T6. The bicycle and vehicle states** (Transportation & Logistics):
- **The bug:** a floating bicycle was seen during a dismount and the move into a pickup truck.
- **Check the bike's:** ground placement, weld cleanup, anchoring, ownership, and the mount and
  dismount transitions.
- **Rules:**
  - bicycles never follow or attach to motor vehicles;
  - the vehicle diagnostics tell bicycle and motor vehicle states apart;
  - the working bicycle controls and the driving systems stay as they are.
- **The bike's cleanup** is part of Q-T11 too.

**Q-T7. The world's edges** (World Development):
- **First, inspect:** is the blue expanse at the edges water, exposed sky or missing terrain?
- **Then propose a light, natural buffer around Westbridge,** so the map never ends abruptly:
  - open countryside, rolling terrain, distant woodland and natural waterways;
  - space kept for future regional roads and expansion corridors;
  - **the proposed farming operation's land near Hartwell Hardware and the end of Westbridge
    kept free;**
  - **Westbridge doesn't become an island, and there's no coast,** without Julie's approval;
  - safe, natural edges, so players and vehicles can't fall off the world;
  - no dense vegetation and no fully built background districts.
- **Approval before building (Executive Development's reading; Julie can waive it):** it's new
  world architecture, so as with the bridges, World sends Julie first:
  - an overhead map;
  - the buffer's design;
  - the kept corridors and farmland;
  - the performance estimate.

**Q-T8. Residential flower beds** (World Development; Residential Development for any bed on its
lots):
- find the empty residential flower beds and plant them with lightweight landscaping: the light
  beds already used in Maplewood;
- Westbridge Residential is still greybox, so these may be Maplewood's or the town line's. World
  lists where they are, with pictures.

**Q-T9. Express Wash's lit trim** (Executive Development; Precision Auto Spa):
- **What was wrong:** the entrance arch's blue neon outline and its teal surround are built from
  straight pieces:
  - they bent about 13° at each joint of the arc;
  - the arc met the side posts at about 37°, 0.1 stud apart.
- **The fix:** a round cap at every joint, so the outline reads as one line. It's in `AutoSpa.luau`
  as of 2026-12-19: 22 small parts, no lights.
- **Applied in Studio** in Executive Development's slot 5 and saved in version 91 (2026-12-19, late).

**Q-T10. Planning labels** (World Development, its item W15):
- hide the floating development labels in normal play;
- keep them visible in Studio's edit view.

**Q-T11. Phone performance** (QA leads the test; Executive Development measures in Studio and
keeps the performance guide; World reviews collision and vegetation; Transportation & Logistics
the bicycle):
- **Julie's phone readings:** memory about 1,035–1,475 MB; ping 31–35 ms.
- **To investigate:**
  - streaming;
  - what stays loaded;
  - unneeded collision geometry;
  - how complex the vegetation is;
  - whether bicycles are cleaned up.
- **The repeat-route test:** the same route several times, recording memory and frame times on
  each lap. Memory that levels off is normal loading; memory that keeps climbing is a leak.
- **Findings first.** Any cut to visuals, trees, shadows or graphics quality needs Julie's approval
  (the standing rule). Tree-line shadows stay on.

- **Studio run 1 (Executive Development, 2026-12-19, version 91): normal loading, no leak.** The server's
  instance count at Maplewood was identical after laps 2–4, the pickup leaves nothing behind, and every memory category
  stayed flat from lap 0 to lap 4. Figures in WESTBRIDGE_PERFORMANCE_GUIDE.md. QA compares the laps; Julie's phone run is run 2.

**How it joins the earlier corrections:**
- **Q-T1 to Q-T4:** the trail's trees, the bridges, the connections and Star Laundry.
- **Star Laundry (Q-T4):** Julie now calls it a furniture reduction. World may take out pieces that
  make it too tight. They're set aside in `ServerStorage.GreyboxReplaced`, never deleted, and listed
  with pictures before and after.
- **The farming operation:**
  - no earlier written request was found, in the repository or in any department's session. Maple
    Creek Valley (section 2) is the only farming note;
  - recorded now as Julie's: its land is kept free (Q-T7);
  - its plan is for Julie to schedule. Section 2 waits for her review of the wider world map.

**Scheduling (Executive Development's proposal):**

| When | Who | What |
|---|---|---|
| **Now** (no Studio) | T&L; QA; World; Executive Development | T&L reads the bike's code. QA writes the repeat-route test sheet. World inspects the edges and Town Hall without changing anything. The Express Wash fix is on disk |
| **T&L's first slot** after the publication | T&L | Reproduce the floating bike. Fixed by December 23, before Gameplay's first Level 11 check |
| **December 20** | Executive Development | The Express Wash joints (15 minutes) and a repeat-route baseline in Studio (about 1 hour), with the coordinated save |
| **When Julie tests version 86 on her phone** | Julie, with QA's sheet | The repeat-route test on the phone |
| **December 21** | World | Town Hall (Q-T5) beside Q-T1 and Q-T4: about 3 hours in all. Fallback December 24 |
| **December 24** | World | The flower beds (Q-T8), with the Directions markers |
| **December 27** | Julie | The edge-buffer proposal (Q-T7) in her decision batch |
| **By January 2** | World | The safe edges, if approved. The full buffer after January 8, unless it's small |
| **January 2** | World | The labels (Q-T10), item W15 as planned; earlier if a turn frees |
| **When building stops for the content freeze** (was January 3) | Executive Development, QA | The repeat-route test again after the freeze, to compare (REPEAT_ROUTE_TEST.md runs 3 and 4) |

**Acknowledged (2026-12-19):**
- **World Development:**
  - Dec 20, read only: the edges, Town Hall and the flower beds located, with pictures;
  - Dec 21: Town Hall first, then the trail trees and Star Laundry, with one closing playtest;
  - Dec 23: the collision and vegetation findings;
  - Dec 24: the flower beds (or Dec 26);
  - Dec 27: the edge proposal;
  - Jan 2: the labels, and the safe edges if approved. The Business District's premises give way
    first if that day overflows.
  - Julie gave World no earlier farming request either.
- **Transportation & Logistics:** the code read today; the bug reproduced in its first slot; fixed
  by Dec 23, ahead of the sedan and SUV. The bike's controls and the driving are unchanged.
  - **The likely cause, found in the code** (shared notes, `tl-qt6-floating-bike.md`):
    - getting off parks the bike at the first spot a downward ray calls ground;
    - the library vehicles' collision boxes don't answer that ray or the clearance test, so a bike
      could be parked inside a pickup or on a raised surface, and left hanging when that moved;
    - nothing compared the spot's height with the rider's feet;
    - the Garage's Ride and Retrieve still worked while seated in the pickup, and Ride would weld
      the bike to the seated rider, so it travelled with the truck.
  - **The fix, drafted and tested off Studio (294 tests pass):**
    - a bike parks only on ground within 2 studs of the rider's feet, clear of every motor vehicle;
    - no riding or Retrieve while seated;
    - a separate `Driving` state for motor vehicles, apart from the bike's `Riding`.
  - **The bike's cleanup (Q-T11):** the server cleans up properly. One small leak on the phone side,
    a listener added each time a parked bike streamed back in, is fixed. It can't explain
    1–1.5 GB.
  - **Booked first in T&L's slot after the publication,** ahead of the sedan and SUV.
- **QA:** the repeat-route test sheet is done: `docs/gameplay/REPEAT_ROUTE_TEST.md` (commit 3a3afea).
  - **The route:** a lap of about 5–6 minutes by bike, from Maplewood Apartments to the Travel
    Center's truck parking and back. It includes a dismount, the Work Pickup out and back, and a
    check that the parked bike stays on the ground (Q-T6).
  - **The laps:** 4–5, plus a reading just after joining.
  - **Where to read the numbers on a phone:**
    - the Developer Console (/console in chat): memory and ping, and memory by category;
    - Performance Stats (Roblox menu → Settings): CPU and GPU frame times. FPS is 1000 ÷ the
      larger of the two.
  - **Normal or a leak:** memory that levels off from lap 2 is normal. A rise every lap is a leak.
  - **Comparisons:** Studio is compared only with Studio.
  - **MOBILE_PLAYTEST_V86.md now has** the retests of Q-T4, Q-T5, Q-T6 and Q-T9 (each once its fix is
    saved) and the rerun when building stops for the freeze (undated since d7d609a).

## 14. Feature tracker: approved features and open decisions (Executive Development, from 2026-12-19)

Since 2026-12-19, Executive Development is the project's central coordinator. Every new feature
Julie approves is listed here, with:
- her confirmed decisions, kept apart from the proposed details that still need her approval;
- the departments involved;
- where its plan is.

| Feature | Confirmed by Julie | Open decisions (proposed) | Departments | Plan | Status |
|---|---|---|---|---|---|
| **Referral-Exclusive Electric Scooter** | 2026-12-19: a stand-up electric kick scooter (not a Vespa or a moped); from Level 1; top speed 28 studs/s; earned only through 10 successful friend referrals; never sold for cash or Robux; for the public launch, without delaying January 8 Also confirmed 2026-12-19 (C7–C15): a live 3D colour preview, reusable for future vehicles; no jumping; the library's paints; three concepts; Gameplay's 7 days; cross-server tracking, analytics and test-only commands; main-save failure tests; no more discussion until January 9. **Open:** P1–P4, P6, P8–P13 (what counts as a referral, once per friend, 3 a day, offline credit, owning it, name, where it's shown, no gift for the friend, saved data, banner wording, measuring), needed by January 9 | T&L, Gameplay, UI/UX & Phone, Marketing & Monetization (no session: Julie forwards), QA | `docs/gameplay/REFERRAL_SCOOTER_PLAN.md` | Planning closed until January 9 (C16). About 22 working days from then. The referral campaign stays off until Roblox's system is eligible and working (C17) |
| Our own sedan and SUV | 2026-12-18: original, light models, with independent wheels, glass and lights, paintable bodies, consistent sizes, shared driveable and display versions; the current ones stay until approved | The pictures (candidates A–C) | T&L; Executive Development reruns Motor Row's vehicles | `docs/world/VEHICLE_LIBRARY.md` section 16 | First Studio slot after the publication |
| Red paintable day cab | 2026-12-18: a future T&L replacement; the white one stays meanwhile | — | T&L | VEHICLE_LIBRARY.md; UPGRADE_BACKLOG.md "Motor Row follow-ups" | Waiting for the next library approval |
| **Launch monetization proposal** | 2026-12-19: a comprehensive proposal is due **January 22**, under the monetization principle in section 12. It covers premium wallpapers, personalized ringtones, premium clothing and outfit collections, the Premium Home Design Kits, exclusive furniture collections, vehicle paint finishes, custom wheels, extra saved outfits, extra saved interior designs, and other cosmetic and lifestyle purchases. For each product: name and description, Robux price, level, one-time or repeatable, development needs, department, time, expected appeal, launch priority. **No products, prices or Creator Hub changes without Julie's approval** | Every price and product; which ones make launch | Marketing & Monetization, with Fashion & Lifestyle, Interior Design (no session: Julie forwards), Residential, T&L and UI/UX | `docs/gameplay/LAUNCH_MONETIZATION_PROPOSAL.md` | **Draft 0 done 2026-12-19 (5e35c00):** 10 product lines (17 products). The ceiling per player rises from 135 Robux to about 2,210 with priority 1 and about 3,540 with priorities 1 and 2: ceilings, not forecasts. About 4 shared days first (one purchase path, one "Buy with Robux" screen, Robux analytics, pass checks). Julie's 8 decisions by Jan 22; questionnaires to the departments with them, answers by Jan 14 (Interior Design's go through Executive Development to Julie); revised Jan 15–21; **delivered Jan 22**. The referral requirements written up by Jan 22 and re-checked on launch day. No Studio time |
| **Store page and launch marketing** | 2026-12-19: plan the game description, the icon, six promotional thumbnails, a launch trailer storyboard, the brand positioning and the player acquisition strategy, using the OpenArt production workflow (`docs/gameplay/WALLPAPER_PROMPTS.md`). The story: from humble beginnings to career success, business ownership and an upgraded lifestyle | All of it | Marketing & Monetization | To come | Acknowledged 2026-12-19: the store page pack on disk by Dec 21 (positioning, description, icon, six thumbnail prompts at Roblox sizes, trailer storyboard, acquisition strategy). Images when Julie has time after Jan 8; final once the Levels 1–30 look is settled (about Jan 28). No Studio time |
| **Names that match other brands** | **Decided 2026-12-19 (evening):** Brookhaven is renamed **Cedarbrook**, Keystone Foods **Harvest Foods**, and the Bank app **Wallet**. Internal ids and saved keys stay where changing them is risky | — | World, Gameplay, UI/UX & Phone, T&L, Marketing | Section 0 | The docs renamed 2026-12-19. The signs, phone and config change at each department's next Studio turn |
| Premium Home Design Kits | 2026-12-15: a future Robux-only monetization feature | Everything; documentation only | Interior Design (no session), Residential | Section 8 above | Not started |
