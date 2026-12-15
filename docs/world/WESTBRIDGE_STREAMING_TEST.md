# Westbridge streaming test (Milestone 12.2 follow-up)

**State:** Authorized 2026-12-15. **Grind Line Test only.** Procedure written; not yet run (Studio
was closed). Results are recorded in section 6 as they're measured.

**Ground rules:**
- **Grind Line Test only.** Every script checks the place before it changes anything. The live
  game, the stable Maplewood baseline (production version 527) and its settings are not touched.
- **Unchanged:** Server Authority stays off. Shadows, the tree line, lighting and graphics quality
  are not changed.
- **Every change is recorded** with its old value (section 3) and can be reversed (section 5).
- **Phone performance stays open** until real phone measurements are written into section 6.

## 1. The question

Today every player loads all of Maplewood **and** all of Westbridge, everywhere:
- the minimum streaming radius is 3,000 studs;
- the farthest point of Westbridge is about 1,810 studs from Maplewood's far corner.

That's fine while Westbridge is grey blocks. With real buildings, every phone would carry the
whole of Westbridge even while working in Maplewood.

**The test answers:**
1. Can each district load by distance, so a player in Maplewood carries little of Westbridge, and
   the other way round?
2. Does anything visibly pop in or leave gaps? In particular, does Maplewood still look whole from
   the bridge and from Westbridge, and does the skyline stay?
3. Do the game's systems keep working: calls, jobs, routes, the bike, homes and rooms? (Milestone
   11.2 already made them streaming-safe.)
4. How much memory does it save on a phone?

## 2. What's compared

| Setting | A: today (control) | B: by district (test) |
|---|---|---|
| `Workspace.StreamingEnabled` | true | true |
| `Workspace.StreamingMinRadius` | 3,000 | **1,000** |
| `Workspace.StreamingTargetRadius` | 3,000 | **1,300** |
| `Workspace.StreamOutBehavior` | Default (unloads only when the phone is short of memory) | **Opportunistic** (unloads what's beyond the target radius) |
| `Workspace.StreamingIntegrityMode` | unchanged | unchanged |
| Skyline model | Persistent (always loaded) | Persistent (unchanged) |

**Why these numbers:**
- **1,000 keeps Maplewood whole while you're in it:** the widest distance across Maplewood,
  tree line to tree line, is about 840 studs.
- **1,300 keeps the next district in view from the bridge,** with room to spare.
- Westbridge's far side (about 1,630 studs from Maplewood's south edge) can unload while you're in
  Maplewood, and Maplewood's far side can unload while you're deep in Westbridge.

**Load stand-ins (Grind Line Test only, removed after):** grey blocks weigh almost nothing, so
memory can't show a difference.
- For the memory part only, a **copy** of Maplewood's real buildings (houses, shops, apartment
  and trees) is placed on the Westbridge sites in a separate folder,
  `Workspace.StreamingLoadTest`.
- That gives Westbridge roughly the detail it will have when built.
- The copy is deleted when the test ends (section 5). Maplewood's own buildings are never moved.

## 3. Configuration changes (with the values before)

| What | Before | During test B | Where |
|---|---|---|---|
| StreamingMinRadius | 3,000 (to be confirmed in Studio before the change) | 1,000 | Grind Line Test, Workspace |
| StreamingTargetRadius | 3,000 (to be confirmed) | 1,300 | Grind Line Test, Workspace |
| StreamOutBehavior | Default (to be confirmed) | Opportunistic | Grind Line Test, Workspace |
| `Workspace.StreamingLoadTest` | doesn't exist | the load stand-ins | Grind Line Test |
| `Workspace:GetAttribute("StreamingTest")` | none | `"B"`, with the before-values saved as attributes `Before_Min`, `Before_Target` and `Before_Out` | Grind Line Test |

Nothing changes in `default.project.json` or `src/`: Rojo doesn't manage these settings, and Rojo
isn't connected to Grind Line Test.

## 4. Procedure

1. **Before any change:**
   - confirm the window is Grind Line Test (place 120349618372230) and that Server Authority is
     off (`AuthorityMode` Automatic);
   - read and record today's streaming values (section 3).
2. **Studio, setting A** (today's settings), in a playtest, at five spots:
   - Maplewood crossroads;
   - the bridge;
   - Commerce Park;
   - Bridge Square;
   - Westbridge's far corner.

   At each spot, record the parts loaded on the player's side, the memory, and what's visible
   (screenshots facing Maplewood and facing Westbridge).
3. **Studio, setting B:** apply section 3's changes, then the same five spots, plus:
   - a bicycle ride Maplewood → Bridge Square → back, watching for gaps or pop-in on the route,
     the tree line, the skyline and Maplewood from the bridge;
   - a quick systems check: a call and a job in Maplewood, the bike, the home, a room.
4. **On your phone:** I save Grind Line Test with setting B and you publish it. Then you:
   - note the memory and frame time at the crossroads and at Bridge Square;
   - ride to Westbridge and back, and say whether anything looked missing or popped in.

   For comparison, either publish setting A again for the same check, or use your usual Maplewood
   numbers.
5. **Results and recommendation** go in section 6 for your decision. Nothing is carried to the live
   game without your approval.

## 5. Rollback (Grind Line Test)

Run in Studio's command bar in the Grind Line Test window, then save:

```lua
assert(game.PlaceId == 120349618372230, "Grind Line Test only")
local ws = workspace
ws.StreamingMinRadius = ws:GetAttribute("Before_Min") or 3000
ws.StreamingTargetRadius = ws:GetAttribute("Before_Target") or 3000
ws.StreamOutBehavior = Enum.StreamOutBehavior[ws:GetAttribute("Before_Out") or "Default"]
local loadTest = ws:FindFirstChild("StreamingLoadTest")
if loadTest then loadTest:Destroy() end
for _, a in { "StreamingTest", "Before_Min", "Before_Target", "Before_Out" } do ws:SetAttribute(a, nil) end
print("Streaming back to", ws.StreamingMinRadius, ws.StreamingTargetRadius, ws.StreamOutBehavior)
```

**Or roll back the whole place:** Grind Line Test version 14 (the approved greybox, before the
streaming test) can be restored from the place's version history, and a local copy is in
`backups/GrindLineTest-westbridge-greybox-v14.rbxl`.

**The live game needs no rollback:** nothing there changes.

## 6. Results

| Spot | A: parts loaded / memory | B: parts loaded / memory | What's visible with B |
|---|---|---|---|
| Maplewood crossroads | — | — | — |
| The bridge | — | — | — |
| Commerce Park | — | — | — |
| Bridge Square | — | — | — |
| Westbridge far corner | — | — | — |

| Check | Result |
|---|---|
| Bike ride: gaps or pop-in | — |
| Calls, jobs, bike, home, rooms with B | — |
| **Phone: memory and frame time** | **open** |
