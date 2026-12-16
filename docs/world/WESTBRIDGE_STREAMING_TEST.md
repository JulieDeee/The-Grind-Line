# Westbridge streaming test (Milestone 12.2 follow-up)

**State:**
- **Studio part:** run 2026-12-15 in **Grind Line Test only**.
- **Phone comparison:** done 2026-12-15. Setting C was tested as Grind Line Test version 16 and
  setting A as version 18, both with the same stand-in buildings.
- **CLOSED 2026-12-15: setting A (3,000 / 3,000) approved and kept.** The streaming investigation
  is closed for this stage of development. No further streaming tests or API permissions are
  needed now. Server Authority stays off.
- **Cleaned up 2026-12-15:**
  - **Removed:** all 31 stand-ins (28,618 parts) and the five test attributes.
  - **Checked:** 13,926 parts, the same as before the test; the greybox's 304 parts and labels are
    kept.
- **Checkpoint:** saved as **Grind Line Test version 20**, "clean Westbridge greybox".

**Ground rules:**
- **Grind Line Test only.** Every script checks the place before it changes anything. The live
  game, the stable Maplewood baseline (production version 527) and its settings are not touched.
- **Unchanged:** Server Authority stays off (checked: `AuthorityMode` Automatic). Shadows, the
  tree line, lighting and graphics quality are not changed.
- **Every change is recorded** with its old value (section 3) and can be reversed (section 5).
- **Phone performance stays open** until real phone measurements are written into section 6.
- **The temporary stand-in buildings are removed** after the phone check (section 5).

## 1. The question

Today every player loads all of Maplewood **and** all of Westbridge, everywhere (the minimum
streaming radius is 3,000 studs). That's fine while Westbridge is grey blocks. With real buildings,
every phone would carry the whole of Westbridge even while working in Maplewood.

**The test answers:**
1. Can each district load by distance, so a player in Maplewood carries little of Westbridge, and
   the other way round?
2. Does anything visibly pop in or leave gaps?
3. Do calls, jobs, the bike and homes keep working?
4. How much does it save on a phone?

## 2. Settings compared

| Setting | A: today | B: first proposal | C: tighter (tested further) |
|---|---|---|---|
| `StreamingEnabled` | true | true | true |
| `StreamingMinRadius` | 3,000 | 1,000 | **400** |
| `StreamingTargetRadius` | 3,000 | 1,300 | **800** |
| `StreamOutBehavior` | Default | Opportunistic | **Opportunistic** |
| `StreamingIntegrityMode` | Default | unchanged | unchanged |
| Skyline, the home, shop counters | Persistent (always loaded) | unchanged | unchanged |

**Load stand-ins:**
- **Why:** grey blocks weigh almost nothing.
- **What:** copies of Maplewood's real buildings were placed on the 31 Westbridge sites, in the
  folder `Workspace.StreamingLoadTest`: 8 houses, the apartment building, Main Street, the
  Community Center and the park. That's **28,618 parts**, about what a finished Westbridge would
  carry; Maplewood itself is about 14,500.
- **Stripped for safety:** the copies keep only shapes, materials and lights. Scripts, prompts,
  sounds, tags and attributes were removed and every piece was renamed, so no game system mistakes
  them for real Maplewood buildings.
- **Maplewood's own buildings were not moved or changed.**

## 3. Configuration changes (with the values before)

| What | Before | Now in Grind Line Test v16 | Where |
|---|---|---|---|
| StreamingMinRadius | 3,000 | 400 | Workspace |
| StreamingTargetRadius | 3,000 | 800 | Workspace |
| StreamOutBehavior | Default | Opportunistic | Workspace |
| `Workspace.StreamingLoadTest` | didn't exist | 31 stand-in buildings, 28,618 parts | Workspace |
| Workspace attributes | none | `StreamingTest = "C"`, `Before_Min = 3000`, `Before_Target = 3000`, `Before_Out = "Default"`, `StreamingLoadTestParts = 28618` | Workspace |

**Not changed anywhere:**
- `default.project.json` and `src/`: Rojo doesn't manage these settings and isn't connected to
  Grind Line Test.
- The live game.

**Side effect in the test copy:** the test player was set to Level 10 and given the bicycle (dev
tools) for the ride, and finished one Gardening job. That's Grind Line Test's Studio data only.

## 4. Results in Studio (2026-12-15)

**How to read these numbers:**
- **"Parts"** are what the player's side of the game holds: the useful number here.
- **Studio's memory and FPS figures aren't phone figures:** Studio runs the server, the player and
  the editor in one program on this PC. Memory moved between 1,800 and 3,000 MB with no link to
  the setting, and FPS (7–24) depends on Studio itself.

### Parts held on the player's side

| Spot | A: today | B: 1,000 / 1,300 | C: 400 / 800 | C: Maplewood parts held | C: stand-in parts held |
|---|---|---|---|---|---|
| Maplewood south edge | 43,580 | 43,562 | **31,997** | 14,260 (all) | 17,188 |
| Maplewood crossroads | 43,778 | 43,656 | **32,248** | 14,511 (all) | 17,188 |
| The bridge | 43,548 | 43,548 | 41,514 | 14,239 (all) | 26,620 |
| Commerce Park | 43,548 | — | 43,548 | 14,239 (all) | 28,618 |
| Bridge Square | 43,548 | — | 30,906 after a short wait | 1,597 | 28,618 |
| Westbridge far corner | 43,548 | 43,548 (after 60 s) | **29,780** | 472 | 28,618 |

**What it shows:**
1. **A (today):** every player holds everything, everywhere: about 43,500 parts with a finished
   Westbridge. That's three times what Maplewood alone needs.
2. **B doesn't separate the districts:**
   - From the Maplewood crossroads, almost all of Westbridge is within 1,300 studs (the farthest
     building site is about 1,330 away), so it all loads.
   - In a full minute at Westbridge's far corner, Maplewood still didn't unload.
   - B is dropped.
3. **C does separate them:**
   - **In Maplewood:** Maplewood stays whole, and about 40% of Westbridge is left out (about 26%
     fewer parts in all).
   - **Deep in Westbridge:** Maplewood unloads within about 10 seconds (14,700 → 470 parts), about
     32% fewer parts in all.
   - **In the middle (bridge, Commerce Park):** both districts are held, which is expected.
4. **Unloading is lazy:** content leaves some time after you've gone, not the moment you cross a
   line. That's Roblox's design (it keeps content while memory allows); on a phone with less
   memory it unloads sooner.
5. **Arrival:** the ground and nearby buildings were ready within 0.1–0.2 s of every jump between
   spots.

### Bike ride with C (crossroads → Bridge Square → crossroads → Maplewood south edge)

| Check | Result |
|---|---|
| Nearby buildings (within 400 studs) not loaded | **none** in 196 checks along the route |
| Ground missing ahead (80 and 200 studs) | none on the roads. 9 misses, all at the end of the ride, where the checks pointed past the map's south edge. |
| Times (game time, bike) | crossroads → Bridge Square 38 s; back 39 s; the same as before the change |
| Worst frame in Studio | 162 ms (Studio's own load; not a phone figure) |

### Systems with C

| Check | Result |
|---|---|
| A call at Westbridge's far corner (Maplewood unloaded) | Rang (Ms. Kim, Gardening at 9 Birch Ct) and was accepted |
| The job while the house was unloaded | The address showed; the target filled in once the house loaded |
| Riding back | Ms. Kim's house had fully loaded on arrival (781 of 781 parts) |
| Finishing | Paid: $50 + $5 tip, 25 XP, skill XP. Correct. |
| The bike | Worked throughout (speed 26) |
| The home | Always loaded (Persistent), unchanged |
| Rooms and ambience | Maplewood stays whole whenever you're in it, so rooms are unaffected |

**Not checked in Studio (needs the phone):**
- What you notice in the distance when content unloads. From the far corner, Maplewood is mostly
  hidden behind Westbridge's buildings anyway.
- Real memory and frame times.

## 5. Phone check (open), then rollback

**Phone check.** Grind Line Test version 16 has setting C and the stand-ins.
1. Publish Grind Line Test (version 16) to the test experience.
2. On your phone:
   - **Joining:** time from tapping Play until you can move.
   - **At the crossroads, then at Bridge Square:** memory and frame time (the developer console's
     Memory and the frame-time readout), and whether it feels smooth.
   - **The ride:** Maplewood → Bridge Square → back. Note anything that pops in, any gaps, how
     steering feels, and whether Maplewood looks right from the bridge.
3. **For comparison, setting A on the phone.** I set A again in the test copy (stand-ins kept,
   so the conditions match), save it, you publish it, and you repeat step 2 at the same spots.
4. The numbers go into section 6.

**Rollback (after the phone check).** Run in Studio's command bar in the Grind Line Test window,
then save:

```lua
assert(game.PlaceId == 120349618372230, "Grind Line Test only")
local ws = workspace
ws.StreamingMinRadius = ws:GetAttribute("Before_Min") or 3000
ws.StreamingTargetRadius = ws:GetAttribute("Before_Target") or 3000
ws.StreamOutBehavior = Enum.StreamOutBehavior[ws:GetAttribute("Before_Out") or "Default"]
local loadTest = ws:FindFirstChild("StreamingLoadTest")
if loadTest then loadTest:Destroy() end
for _, a in { "StreamingTest", "Before_Min", "Before_Target", "Before_Out", "StreamingLoadTestParts" } do ws:SetAttribute(a, nil) end
print("Streaming back to", ws.StreamingMinRadius, ws.StreamingTargetRadius, ws.StreamOutBehavior)
```

**Other ways back:**
- **The whole place:** Grind Line Test version 14 (the approved greybox, before this test) from the
  place's version history, or the local copy `backups/GrindLineTest-westbridge-greybox-v14.rbxl`.
- **The live game** needs no rollback: nothing there changed.

## 6. Phone results

### Setting C (400 / 800), recorded 2026-12-15

**Conditions:**
- Grind Line Test as you published it, presumed version 16: setting C with the 31 stand-in
  buildings (28,618 parts) installed.
- Nine screenshot readings from the phone's developer stats.
- Readings are single moments, not continuous profiler recordings. Place names are inferred from
  what was on screen.

| # | Where | Memory | CPU | GPU | Ping |
|---|---|---|---|---|---|
| 1 | Maplewood crossroads | 1,529.03 MB | 23.21 ms | 22.66 ms | 42 ms |
| 2 | Maplewood residential | 1,500.00 MB | 19.69 ms | 21.46 ms | 34 ms |
| 3 | Westbridge stand-in shops | 1,524.08 MB | 23.68 ms | 23.43 ms | 43 ms |
| 4 | Westbridge apartments | 1,319.18 MB | 16.44 ms | 16.75 ms | 31 ms |
| 5 | Commerce Park | 1,318.65 MB | 15.13 ms | 14.95 ms | 43 ms |
| 6 | Commons park area | 1,485.98 MB | 18.50 ms | 18.50 ms | 40 ms |
| 7 | Bridge, facing Maplewood | 1,330.12 MB | 21.09 ms | 20.56 ms | 37 ms |
| 8 | Linden Court | 1,357.81 MB | 16.21 ms | 16.48 ms | 31 ms |
| 9 | Westbridge entrance | 1,536.59 MB | 15.80 ms | 14.87 ms | 31 ms |

**Summary:**

| Measure | Setting C | Maplewood baseline (version 508, no Westbridge) |
|---|---|---|
| Memory, average | **1,433.49 MB** | 1,118 MB |
| Memory, lowest / highest | 1,318.65 / 1,536.59 MB (a 217.94 MB spread) | — |
| Frame time, average of the slower of CPU and GPU | **19.12 ms** | 22–34 ms (CPU) |
| Frames per second, estimated | **42–66** | about 29–45 |
| Ping, average | about 37 ms | — |

**What it shows:**
- **Frame times are good.** Every reading is 15–24 ms (about 42–66 FPS), at or below the Maplewood
  baseline's 22–34 ms, with about three times the world content loaded nearby.
- **Memory is 28.2% above the Maplewood baseline on average.**
  - It carries the stand-in Westbridge: 28,618 parts, about twice Maplewood's own.
  - The baseline was Maplewood alone, so this isn't a like-for-like comparison. The setting A
    readings below are.
- **Memory moves with location, as streaming should make it:**
  - **Lowest (about 1,320 MB)** deep in Westbridge (Commerce Park, the apartments), where much of
    Maplewood can unload.
  - **Highest (about 1,500–1,540 MB)** in Maplewood and at the Westbridge entrance, where both
    districts are within range.
  - That matches the Studio part counts (section 4).
**What you noticed on the ride (setting C):**
- **Joining:** the game loaded immediately (not timed).
- **One freeze,** when leaving the apartment and turning toward Westbridge.
  - **Not investigated yet, by your decision:** both settings are compared first.
  - Recorded so the setting A ride can watch the same moment.
- **No other freezes, and no movement pull-back.**
- **No pop-in:** no buildings, trees or other things appearing or disappearing during the ride.

### Setting A (today: 3,000 / 3,000), recorded 2026-12-15

**Conditions:**
- Grind Line Test version 18, published by you: setting A, with the same stand-in buildings.
- Six screenshot readings from the phone's developer stats; no Maplewood spots this time.

| Where | Memory | CPU | GPU | Ping |
|---|---|---|---|---|
| Commerce Park | 1,230.35 MB | 17.73 ms | 10.62 ms | 32 ms |
| Commons Loop | 1,232.16 MB | 17.51 ms | 17.85 ms | 37 ms |
| Bridge Square | 1,250.44 MB | 17.31 ms | 13.11 ms | 31 ms |
| Business District | 1,263.93 MB | 15.27 ms | 12.35 ms | 32 ms |
| Motor Row | 1,350.37 MB | 17.61 ms | 12.36 ms | 34 ms |
| Westbridge Bridge | 1,461.02 MB | 17.07 ms | 11.96 ms | 35 ms |

**Summary:**
- **Memory:** average 1,298.05 MB, range 1,230.35–1,461.02 MB.
- **Frame time:** the slower of CPU and GPU averages 17.14 ms, about 56–65 FPS.
- **Ping:** average 33.5 ms.
- **Your ride:** **no freezes.**

### Were the two tests the same apart from the setting?

**Checked:**
- **The Studio copy published as version 18:**
  - **Setting A:** 3,000 / 3,000, unloading Default, `StreamingTest = "A"`.
  - **Stand-ins:** the same 31 stand-in buildings with the same 28,618 parts.
  - **Server Authority:** off (Automatic).
- **Between versions 16 and 18, only the three streaming values and that one label were changed.**
  The stand-ins weren't touched (section 3).

**Not checked:**
- **The published copy itself.** Reading a place file from Roblox needs an API permission that
  isn't granted for Grind Line Test, and I don't grant permissions myself. If you want this
  confirmed, the place's version history in Creator Hub shows which version is published.

**What differed between the two phone tests:**
- **Places and numbers of readings:** C had 9 readings, 2 of them in Maplewood. A had 6, all in
  Westbridge.
- **Single moments, not recordings:** each reading is one moment of one session. Memory on a phone
  also depends on how long the session has run and what has been looked at.

### The comparison, like for like

| Comparison | A: memory | C: memory | A: frame time (slower of CPU/GPU) | C: frame time |
|---|---|---|---|---|
| All readings | 1,298 MB (6) | 1,433 MB (9) | 17.1 ms | 19.1 ms |
| **Westbridge readings only** | **1,298 MB (6)** | **1,410 MB (7)** | **17.1 ms** | **18.2 ms** |
| **The same three places** (Commerce Park, the bridge, the Commons) | **1,308 MB** | **1,378 MB** | **17.6 ms** | **18.2 ms** |
| Commerce Park | 1,230 MB | 1,319 MB | 17.7 ms | 15.1 ms |
| The bridge | 1,461 MB | 1,330 MB | 17.1 ms | 21.1 ms |
| The Commons | 1,232 MB | 1,486 MB | 17.9 ms | 18.5 ms |
| Freezes on the ride | **none** | one (leaving the apartment toward Westbridge) | | |

**What it shows:**
- **Even counted like for like, setting C saved nothing on your phone.**
  - Westbridge readings only: A used about **8% less memory** and had about **6% shorter frames**.
  - The same three places: A used about **5% less memory**.
  - Single readings go both ways (the bridge favours C), so the honest summary is: no gain from C,
    and probably a small cost.
- **Why the Studio part counts didn't carry over (likely, not proven):**
  - Studio counted what the player *holds*.
  - On a phone with enough memory, setting A loads everything once when you join and then leaves
    it alone.
  - Setting C keeps loading and dropping buildings as you ride. That extra work shows as memory
    churn and longer frames.
  - Your one freeze, turning toward Westbridge, fits a large batch of Westbridge buildings arriving
    at once. It wasn't investigated, as you asked, and it didn't happen with A.
- **Against the Maplewood baseline:** A's average is 1,298 MB, about **16% above Maplewood alone**
  (1,118 MB), while carrying a stand-in Westbridge about twice Maplewood's size. Frame times are
  better than the baseline's 22–34 ms.
- **The safety net still works:** setting A still unloads content when a phone runs short of
  memory (Default). That protects lower-memory phones without the constant swapping C causes.

## 7. Recommendation

**Keep setting A, today's 3,000 / 3,000 with Default unloading, for Westbridge and the live game.**
- **Nothing to change:** it's the live game's current setting and the stable Maplewood baseline's.
- **It did best on your phone:** lower memory, shorter frames and no freezes, with a full-size
  stand-in Westbridge loaded.
- **Setting C is not adopted.**

**Kept open:**
- **Phone checks as each real area is built** (already in the plan), against these numbers:
  - about **1,300 MB** in Westbridge;
  - about **17 ms** frames.
- **If memory becomes a problem on a lower-memory phone later,** the next things to try are Roblox's
  SLIM distant models or a middle radius. Each would be its own test, with your approval.

**Done 2026-12-15:** you approved keeping setting A. The stand-ins and test labels were removed,
and the clean greybox was saved as Grind Line Test version 20. Phone checks continue at the major
12.3 construction checkpoints, against this section's numbers.
