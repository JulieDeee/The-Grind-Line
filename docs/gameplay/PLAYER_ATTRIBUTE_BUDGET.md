# The Player's attribute budget

Gameplay keeps this budget (Executive Development, 2026-12-19). The list itself is code:
`src/shared/Util/PlayerAttributes.luau`, and `tests/run.luau` holds every script to it.

## The limit

- Roblox gives all of one instance's attributes **1,024 bytes** together. Each attribute costs about
  its name, plus its value, plus 10 bytes (QA's measure). A number is 8 bytes, true or false is 1,
  and a string is its length.
- Past the limit, `SetAttribute` throws "Attribute total payload exceeds 1024 bytes", and the code
  after it never runs. That stopped version 87's driving halfway through getting in, on a well-used
  save.
- A string is also refused over 50 characters (a separate limit).
- **Only the server applies the 1,024 bytes** (T&L's stress test, 2026-12-19). A player's own
  screen copy of its Player never refuses: T&L set 200 attributes there, about 7,000 bytes, and
  every one was taken. On the same existing player, the server refused after 21 more (QA's
  recheck, f04c398), which fits the room the measure below leaves. So the server's attributes are
  the budget that matters.
- Every player's screen sees the server's attributes on a Player. An attribute a player's own
  screen sets on itself is never replicated, and the server never sees it. It costs only that
  screen's memory, so it's still kept small and counted below for performance, not for the limit.

## What was on the Player (before 2026-12-19)

The worst case for a well-used save was about **1,281 bytes**. 109 of them were Fashion's two
Threads testing notes, since deleted (7518f07), so they're not listed here:

| Writer | Attributes | Worst case |
|---|---|---|
| PlayerDataService (Gameplay) | Cash, Level, XP, Stars, settings, Fitness, DataLoaded | 370 |
| PlayerDataService (Gameplay) | `SkillXP_` for each of the 7 skills | 268 |
| InventoryService (Gameplay) | `Equip_` for each tool slot with a pro item (14 slots; 12 have one) | 460 |
| MovementService (Gameplay) | WalkSpeed, WalkSpeedFrom | 57 |
| VehicleService (T&L) | Riding | 17 |

Both big groups were never read:
- **`Equip_`:** nothing read it since it was added in Milestone 5.1. Other players see the tool
  itself (Phase 5.4).
- **`SkillXP_`:** the Skills app asks the server (`GetSkills`, `SkillsUpdate`).

## The fix (in Studio and on main since 2026-12-19: 8f463f1)

Julie approved this separate repair on 2026-12-19. It is published on its own, apart from Levels 11
and 12 and from the driving fix.

- **`Equip_` and `SkillXP_` are no longer written.** That frees about 730 bytes, and nothing that
  reads the Player changes.
- **Gameplay's writes can't throw.** PlayerDataService, InventoryService and MovementService write
  only through `PlayerAttributes.set`. It catches a refused write, warns once per player and name,
  and keeps the old value. It also writes only when the value changes.
  - This is the fix Department 12 found was needed: `PlayerDataService.update` rewrites the
    attributes after every change, and on a full Player that used to stop a job completion or a
    purchase after its data change had landed.
- **Nothing was moved to a child Folder.** Nothing reads the two groups, so stopping them is
  simpler than moving them. Moving them would also have cost the same network traffic: a Player's
  children replicate to every client, just as its attributes do (Julie: "Do not simply move
  excessive data elsewhere without considering replication and performance").

**Measured in Studio, the final figure Julie asked for** (Gameplay, slot 2a, 2026-12-19 late). T&L's
`DrivingRole` guard and Fashion's changes (7518f07) were in Studio. The save was well used:
`"xp=4000 full"`, Level 11, a pro item in every tool slot, XP in every skill.
- **The server (held to the limit):** 17 attributes. That's about 375 bytes by Roblox's own count
  (38 of the 60 small numbers an empty Player takes still fit) and 427 by the estimate. No `Equip_`,
  `SkillXP_` or Threads note, and no "Attribute total payload" line.
- **The player's own copy (for performance):** the same 17, 427 by the estimate, nothing extra.
  `Riding` and `DrivingRole` show only while riding or driving.
- **The character:** Fashion's ThreadsOn and ThreadsWearing, about 47 bytes by the estimate.
- Before Fashion's changes it was 19 attributes on the Player, about 430 bytes (486 by the
  estimate).

## The budget now

| Owner | Attributes | Where | Worst case |
|---|---|---|---|
| Gameplay: PlayerDataService | Cash, Level, XPIntoLevel, XPForNext, TotalXP, Stars, Vibrate, EventReminders, RotatePortrait, PhoneExpanded, InviteFrom, ShowEarnings, FitnessLevel, FitnessXP, DataLoaded | server | 370 |
| Gameplay: MovementService | WalkSpeed, WalkSpeedFrom | server | 57 |
| T&L: VehicleService | Riding | server | 17 |
| **The server's attributes: every screen sees them, and the limit applies** | | | **444** |
| T&L: DrivingController | DrivingRole | own screen | 30 |
| **A player's own copy, for performance only** | | | **474** |

- **The budget is 896 bytes, for the server's attributes.** The last 128 of the 1,024 are a
  margin, because the cost is an estimate. Room left: **452 bytes**, about thirteen more numbers or
  booleans.
- **Fashion's seven Threads testing notes are deleted** (7518f07), from the code and from the list:
  ThreadsLeftOff and ThreadsScreenWait (server, 109 bytes), and ThreadsJoinMode, ThreadsJoinPieces,
  ThreadsJoinSeconds, ThreadsJoinRetried and ThreadsJoinFailed (own screen, 171 bytes).
- **The own-screen ones** aren't held to the limit, since nothing refuses them (T&L). They're kept
  listed and small, because every attribute is something that screen holds and watches. The tests
  still hold the stricter sum, 474 within 896, which costs nothing today.
- **Who reads them:** the phone (Department 12) reads PlayerDataService's money, level and six
  settings, and also FitnessXP, WalkSpeed, WalkSpeedFrom and DrivingRole. The phone writes nothing
  on the Player. Renaming or moving any of these needs Department 12 to follow (and Dept 03 to
  review PhoneController), so ask first.
- **The Level 11 and 12 work and version 6 add nothing on the Player.** The Studio-only
  `StudioV5Start` is on ServerStorage.

## Who may add what

1. **Every Player attribute is listed** in `Util/PlayerAttributes`, with its owner, its kind, a
   string's longest value, and whether the server or the player's own screen writes it. A script
   that writes an unlisted name fails the tests, and so does a name built from a pattern (like
   `Equip_{slot}`).
2. **New replicated player data must be reviewed by Gameplay before being introduced** (Julie,
   2026-12-19: an ongoing requirement). That means any new attribute on the Player, and also any new
   Folder, value or other child under the Player, its character or its backpack, since those
   replicate to every client too. Ask through Executive Development, with what it holds, its
   largest size, how often it changes and who reads it. A new attribute also needs room under the
   budget.
3. **Only small, player-wide values go on the Player:** money, level, settings, a mode the HUD or
   phone shows. Anything about one job, home, interior, vehicle or item goes on that thing's own
   instance (Interiors' standard: at most 512 bytes per instance), or in a remote sent only to the
   players who need it. Moving data off the Player into a child doesn't make it cheaper: think about
   who receives it and how often.
4. **Never write an attribute in the middle of a step** that must finish (getting in, completing a
   job, a purchase). Write it last, or through `PlayerAttributes.set` or a `pcall`, so a refusal
   can't stop the step.
5. **Diagnostics for testing** count like anything else. Take them off when the test is done, or
   keep them in the budget.

## Notes for the other owners

- **T&L:** `DrivingController` now sets `DrivingRole` last in getting in, in a `pcall` (78b515c),
  so a full Player can't stop it.

## How it's checked

- **Tests** (`tests/run.luau`, "the Player's attributes stay within Roblox's 1,024 bytes"):
  - the list's worst case is within the budget;
  - every Player attribute any script writes is listed;
  - Gameplay's services write only through `set`;
  - `set` on a Player that refuses past 1,024 bytes never throws.
- **In Studio, on a well-used save:**
  - `game.ServerStorage:SetAttribute("StudioV5Start", "xp=4000 full")` before Play. That starts on
    a version 5 save with a pro item in every tool slot and XP in every skill.
  - During Play, a server check copies the Player's attributes onto a Folder and finds the room
    left by Roblox's own count. That gives the real payload, not the estimate. The player's own
    copy is counted by adding up its attributes, since it never refuses.
  - QA's log check L3 ("Attribute total payload exceeds 1024 bytes") runs for the whole playtest.
