# The Grind Line — Pre-Production Response

> Status: **planning only.** No Roblox code, place file or assets exist yet. The visual mockups in `mockups/index.html` are **browser concept mockups (HTML/SVG)**, not the Roblox implementation. The playable game will be built in Roblox Studio with Luau.

---

## 0. Local environment (inspected 2026-12-07)

| Tool | Status |
|---|---|
| Project folder | Empty (brand new) |
| Roblox Studio | Installed (`%LOCALAPPDATA%\Roblox\Versions` present) |
| Rokit (toolchain manager) | Installed |
| Rojo | Installed (via Rokit) |
| Wally (packages) | Installed |
| Selene (linter) / StyLua (formatter) | Installed |
| Git | Installed — folder is **not** a repo yet |
| Node | Not installed (not needed) |

This is a complete professional Roblox toolchain, so the recommended workflow is **Rojo + Git** (section 3).

---

## 1. Interpretation of the concept

The Grind Line is a **phone-driven career sim**. The phone is not a menu — it is the *source of play*. Every session is a stream of small, well-paced decisions: *who's calling, is it worth it, can I do it well?* Money is the visible score; the city is the visible progress bar.

The three pillars I'd protect above everything else:

1. **The call moment.** The ring, the caller card, the "Answer" button. It must feel like a little gift every time. Sound, haptic-style screen shake, caller portrait, a pay number in gold.
2. **Short, tactile jobs.** 60–120 seconds, with an obvious *before → after* transformation (tall grass → stripes, dirty car → shine, weedy bed → flowers). Players should be able to screenshot the result.
3. **Visible lifestyle gains.** Every ~10 minutes the player should own or unlock something they can *see* (a mower upgrade, a bike, a new apartment item, a new caller).

Everything beyond Maplewood (businesses, Wall Street, airport) is long-term scaffolding. Phase 1 should prove only one thing: **after the first job, players want to answer the next call.**

---

## 2. Architectural concerns and recommended improvements

### 2.1 Data safety
- **Use ProfileStore (via Wally) instead of raw DataStoreService calls.** It provides session locking (prevents duplication when a player hops servers), retry/backoff, and auto-save. Rolling our own is the #1 source of data-loss bugs on Roblox.
- **Versioned schema + migrations.** Every profile carries `DataVersion`. A `Migrations` module upgrades old profiles step by step on load. Never delete fields in place.
- **Failed loads kick, never default.** If a profile can't be loaded, the player is kicked with a friendly message rather than spawned with $0 and later overwriting real data.

### 2.2 Server authority for mini-games
Mini-games are inherently client-driven (the player moves the mower), so "server-side validation" needs a concrete design:
- The **server owns the job instance**: which site, which targets (grass cells, dirt spots, weeds), start time, and expected reward.
- The client sends **intent events** (`TaskAction(jobId, targetId)`), not "I finished, pay me".
- The server checks each action: the target exists and isn't already done, the player's character is within range of that target, and actions aren't arriving faster than humanly possible.
- Completion requires **≥ X% targets done** *and* a **minimum elapsed time**. Reward amounts come only from server config — the client never sends a number.
- All remotes are **rate-limited per player** and arguments are **type-checked**.

### 2.3 Multiplayer job collisions
Two players taking Mrs. Henderson's garden at the same time is a real problem. Recommendation:
- Each job type has **multiple sites** (e.g., 6 lawns, 4 driveways, 5 gardens). The server **reserves** a free site when a call is offered.
- Job visuals (grass state, dirt, weeds) are **client-local per player** — the other player sees a neutral version of the lawn. This keeps replication cheap and avoids griefing.
- If all sites of a type are busy, CallService offers a different job type.

### 2.4 Lawn-mowing performance
A grid of ~400 cells per lawn, rendered client-side only for the active job, then destroyed. Cut cells swap to a short striped part. No server replication of grass. (Terrain grass isn't controllable enough for this.)

### 2.5 Compact world for a walking start
Players start without a vehicle, so the Phase 1 neighborhood should fit in roughly **350 × 350 studs**: apartment to farthest job ≤ ~25 seconds on foot. The bicycle should then feel like a real upgrade (~1.6× speed).

### 2.6 Calls cadence
- First call fires **~10 s** after spawn (scripted Mrs. Henderson).
- After each completion, the next call arrives in **5–12 s** — fast enough to sustain the loop.
- While idle, a call rings every ~45 s. A missed call goes into **Recent calls** so it isn't lost.
- Only **one active assignment** at a time in Phase 1.

### 2.7 Reputation stars (+1 / −1)
Reputation is counted in **stars**. It's simple and easy to read at a glance:

| Outcome | Stars |
|---|---|
| Job **finished** | **+1 ★** |
| Job **accepted but not finished** (player cancels it, or the time limit runs out) | **−1 ★** |
| Call **declined** or **missed** (never accepted) | 0 (no penalty, per the brief) |
| Player disconnects / server shuts down mid-job | 0 (no penalty for leaving the game or crashes; confirmed by owner, can revisit if players abuse it) |

Rules:
- Every accepted job gets a **time limit** of about 3× its estimated duration (e.g., ~4–5 min for a 90 s job). The tracker shows the timer only in the last 60 s, so it never feels stressful.
- Pressing **Quit job** shows a confirmation: *"Quitting will cost you 1 ★. Quit anyway?"*
- Stars **never go below 0**.
- Stars gate better callers (e.g., Priya calls at 3 ★, Rare calls start at 10 ★), so −1 matters without being harsh.
- The customer's 1–5 star **review** on the completion screen stays separate: it reflects job quality and decides the tip. It does not change the reputation stars.
- `ReputationService` applies all changes on the server. The client cannot add or remove stars.

### 2.8 Platform / policy considerations
- **Age 10+:** no player-authored text in Phase 1. Later features (business names, player-to-player postings) must go through `TextService:FilterStringAsync`.
- **Wall Street / Empire Exchange:** design it as skill-based business analysis with deterministic or event-driven price moves — never paid entry, never randomized payout tied to Robux. Avoid anything that reads as gambling under Roblox policy.
- **Player-to-player employment:** treat as a separate, later project. It touches the in-game economy between real players and needs anti-scam/escrow design.
- **"No real phone calls":** all calls are in-game UI only. Do not use Roblox experience notifications or anything that resembles real contact info. NPC "phone numbers" should be shown as `555-xxxx` style or omitted.
- **Avatar customization:** Roblox avatars only allow limited face customization. Plan clothing/accessories around Roblox's layered-clothing and HumanoidDescription systems.

### 2.9 Structure
- **Services (server) / Controllers (client)** with a tiny custom loader rather than a heavy framework — easy to read, no lock-in.
- **Config modules are data, not logic.** New jobs/NPCs/items are added by editing tables only.
- **Job templates:** each job type is a module implementing `setupServer(site)`, `setupClient(site)`, `validateAction(...)`, `isComplete(...)`. Lawn mowing, car washing and gardening are three implementations of the same interface.
- **Networking:** one `Net` module that creates and types all remotes in one place.

---

## 3. Proposed project structure (Rojo + Git)

### 3.1 Workflow
- **Code lives on disk** (`src/`), synced into Studio live with Rojo. Edited in VS Code (Luau LSP extension), linted with Selene, formatted with StyLua, versioned with Git/GitHub.
- **The world (map, models, UI art) lives in the place file**, built in Studio. Rojo manages only code containers, so builders and scripters never overwrite each other.
- Commit the place file periodically as `place/TheGrindLine.rbxl` (or keep it published on Roblox and back it up via File → Save Copy). Optionally use Team Create for multiple builders.
- Branch per feature (`feature/lawn-mowing`), PR to `main`.

Day-to-day:
```powershell
rojo serve
```
Then in Studio: Rojo plugin → **Connect**.

### 3.2 Folder layout
```
Pocket Empire/
├─ default.project.json        # Rojo mapping
├─ rokit.toml                  # pins rojo/wally/selene/stylua versions
├─ wally.toml                  # ProfileStore, etc.
├─ selene.toml / stylua.toml
├─ docs/
├─ mockups/                    # browser concept mockups (not the game)
├─ place/TheGrindLine.rbxl     # world geometry (Studio-owned)
└─ src/
   ├─ server/                  -> ServerScriptService.Server
   │  ├─ init.server.luau      # boots services
   │  ├─ Services/
   │  │  ├─ PlayerDataService.luau   # ProfileStore, migrations
   │  │  ├─ EconomyService.luau      # cash, purchases, transactions log
   │  │  ├─ ProgressionService.luau  # XP, levels 1–10
   │  │  ├─ ReputationService.luau
   │  │  ├─ CallService.luau         # call generation & offers
   │  │  ├─ JobService.luau          # job lifecycle, validation
   │  │  ├─ NPCService.luau          # customer NPC spawning/animation
   │  │  └─ InventoryService.luau    # equipment + bicycle
   │  ├─ Jobs/                  # server half of job templates
   │  │  ├─ LawnMowing.luau
   │  │  ├─ CarWash.luau
   │  │  └─ Gardening.luau
   │  └─ Data/Migrations.luau
   ├─ client/                  -> StarterPlayerScripts.Client
   │  ├─ init.client.luau
   │  ├─ Controllers/
   │  │  ├─ PhoneController.luau
   │  │  ├─ UIController.luau        # HUD, toasts, payment animation
   │  │  ├─ NavigationController.luau# beam + waypoint marker
   │  │  └─ JobController.luau       # loads client job module
   │  ├─ Jobs/                  # client half (visuals/input)
   │  └─ UI/                    # UI components (built in code)
   └─ shared/                  -> ReplicatedStorage.Shared
      ├─ Config/
      │  ├─ Jobs.luau  NPCs.luau  Levels.luau
      │  ├─ Items.luau Rewards.luau Districts.luau
      ├─ Net.luau              # all RemoteEvents/Functions
      ├─ Theme.luau            # palette, fonts, sizes
      └─ Util/
```
Reserved for later (not created in Phase 1): VehicleService, PropertyService, BusinessService, Careers config.

---

## 4–9. Visual mockups
See **`mockups/index.html`** (open in any browser). Contents:
4. Starter neighborhood (top-down plan with job sites and travel times)
5. Starter apartment (cutaway)
6. Smartphone home screen
7. Incoming job call
8. Job completion / payment screen
9. Desktop HUD and mobile HUD

---

## 10. Two-week playable prototype plan

Assumes one experienced Roblox developer working with me; numbers are realistic but not padded. Week 1 = Milestones 1–2, Week 2 = Milestone 3–4.

| Day | Focus | Done when |
|---|---|---|
| 1 | Repo, Rojo project, toolchain pins, Net/Theme/Config skeletons, ProfileStore wired | Player joins, data loads & saves, `$0 / L1` appears |
| 2 | Greybox neighborhood (roads, 8 lots, apartment, shops, park) at final scale; spawn in apartment | Walk apartment → farthest lot in ≤ 25 s |
| 3 | Phone UI shell: open/close, home screen, app grid, desktop + mobile layouts | Phone usable via mouse, touch, and a key (`P`) |
| 4 | CallService + incoming call screen, ringtone placeholder, accept/decline, Recent calls | Scripted first call at ~10 s |
| 5 | NavigationController (beam + marker + distance), JobService lifecycle, site reservation | Accept → marker → arrive → job starts |
| 6 | **Lawn mowing** client grid + server validation; payment animation; XP/level | **Milestone 2: full loop end-to-end** |
| 7 | Buffer / bug fixing / playtest #1 (internal) | Loop works 10× in a row with 2 players |
| 8 | **Gardening** (weeds, leaves, plant, water) | Second job type complete |
| 9 | **Car washing** (soap, scrub, rinse, polish) | Third job type complete |
| 10 | 3 NPCs with portraits + 6–8 call variants; reputation stars (+1 finish / −1 quit or time-out), job time limit, quit confirmation, customer review; referrals unlock NPC 3 | Calls vary meaningfully |
| 11 | Bank + The Grind Line apps; equipment upgrades; bicycle shop purchase + bike riding | First purchase at ~10–15 min |
| 12 | Art pass on the neighborhood (replace greybox), lighting, skyline backdrop, title screen | Screenshots look like the brief |
| 13 | Exploit tests (remote spam, teleporting, wrong job IDs), save/load/migration tests, mobile test | Test checklist passes |
| 14 | Balance pass + "first 15 minutes" playtest with fresh players, fix list | Prototype tag |

**Explicitly out of the 2 weeks:** dog walking, cleaning, delivery, districts 2+, businesses, cosmetics shop, monetization.

### Phase 1 balancing draft
| Item | Value |
|---|---|
| Gardening | $50 / 25 XP |
| Lawn mowing | $75 / 35 XP |
| Car washing | $100 / 45 XP |
| Avg loop (travel + job) | ~2.5 min |
| Bicycle | $300 (≈ 12–15 min) |
| Better mower / sponge kit / gloves | $150–$250 (speeds job ~20%) |
| Level curve | 25, 60, 90, 120, 150, 180, 210, 240, 270 XP per level (first job levels you up; L10 ≈ 90 min), see `src/shared/Config/Levels.luau` |

---

## 11. Required assets

### 3D
- Starter apartment interior (bed, sofa, kitchenette, desk, rug, plants, window)
- 8 house variants (3 base shapes × color/trim variants) with yards, driveways, fences, mailboxes
- Roads, sidewalks, curbs, crosswalks, streetlights, trees (3 types), hedges, flower beds
- Park: paths, benches, fountain, playground, pond
- Shop strip: grocery, bike shop, clothing shop facades with signage
- Distant skyline backdrop (low-poly towers, billboard-like)
- Job props: push mower (2 tiers), grass cell, hose, bucket, sponge, polish cloth, car (sedan, 2 colors), dirt decals, weeds, leaf piles, flowers, watering can, trowel
- Bicycle (rideable)
- Destination marker (ring + arrow)

### Animations
- Push mower walk, scrubbing, spraying hose, kneel-and-pull (weeding), watering, raking
- Bicycle ride (idle + pedal)
- NPC: idle, wave, thumbs-up/celebrate, talk-on-phone
- Player: answer phone (lift phone), cheer on payment

### Sound effects
- **Signature ringtone** (original, 3–4 s loop, the game's audio identity)
- Phone open/close, app tap, notification ping, call accept/decline
- Cash register / coin burst, XP tick, level-up fanfare, star rating chimes
- Mower engine loop, grass-cut rustle, water spray, scrub squeak, sparkle/polish ding, weed pop, digging, watering
- Ambient: birds, light traffic, kids in park (distant), wind in trees
- Bike bell, footsteps on grass

### UI
- Logo (phone + rising skyline/graph), title screen background
- Phone frame (1 base model), wallpapers (3), app icons (Grind Line, Bank, Maps, Contacts + locked placeholders)
- NPC portraits (3 for Phase 1)
- HUD: cash pill, level badge + XP bar, assignment tracker card, compass/marker arrow
- Call card, completion card, star rating, coin/cash particle sprites, toast notifications
- Icon set (cash, XP, star, rep, clock, lock, map pin)

---

## 12. How each asset should be produced

| Category | Approach | Examples |
|---|---|---|
| **Procedural (generated by code at runtime)** | Luau scripts build them from parts/data | Lawn grass grids & mow stripes, dirt spots on cars, weed/leaf scatter, flower planting slots, navigation beam & marker, coin particle bursts, road/sidewalk layout from a grid, XP bar & all phone UI frames (built in code, styled from `Theme`) |
| **Roblox primitives (Parts/Unions with rounded corners, MeshParts from Studio)** | Fast to build in Studio; use rounded wedges/cylinders + materials (SmoothPlastic, Concrete, Wood) and SurfaceAppearance for polish | Roads, curbs, fences, mailboxes, benches, simple houses for greybox → shipping-quality with bevels, streetlights, shop facades, skyline backdrop, planters, park paths |
| **Custom modeling (Blender → MeshPart)** | Needed for the "rounded, polished, not LEGO" look | Hero houses (3 base shapes), apartment furniture, push mower, sedan car, bicycle, trees/hedges (or Toolbox-verified), hose/bucket/watering can, phone 3D model (for answer animation) |
| **Custom 2D art** | Figma/Illustrator → upload as Decals/Images | Logo, app icons, NPC portraits, wallpapers, title background |
| **Custom audio** | Composed/licensed, uploaded to Roblox | Signature ringtone, level-up fanfare; general SFX can come from Roblox's licensed audio library |
| **Animations** | Roblox Animation Editor / Moon Animator | All character animations listed above |

Note: Blender is connected to this environment, so custom meshes can be prototyped here and exported as FBX for Studio import.

---

## Next step
On approval, I'll initialize Git, create the Rojo project and toolchain files, and start Day 1 (data + config skeleton) — then the greybox neighborhood.
