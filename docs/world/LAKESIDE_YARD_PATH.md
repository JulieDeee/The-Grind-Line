# Lakeside Event Rentals: a wider path to the yard door (World, 2026-12-28; Julie's yes, for the next save)

**Status: Julie said yes (2026-12-28, through Executive Development).** It goes into Studio with the next save, not the
one QA was checking that day, together with Gameplay's two mowing areas in the same turn. Until then it lives on the branch
`world/lakeside-yard`, so main's kit still matches Studio. Nothing is in Studio yet.

**The find (Gameplay, its turn 2 of the save after 156):** the paved path along the warehouse's north wall to the
yard door (`Site.Paving.YardPath`, z −730 to −728, x −348 to −284) is only about 1.8 clear between the wall's base
and the tent yard's fence: 1.80 at the panels, 1.68 at the posts. In a Play, the fence moved 2.4 toward Commerce Way
with the paving as wide was walked freely.

| File | What it is |
|---|---|
| `tools/westbridge-build/EventRental.luau` | `YARD_SHIFT` (0 now, 2.4 on Julie's yes) and `ER.yardPath()` |
| `tools/westbridge-plan/lakeside-yard-path.luau` | the checks |

## 1. What moves

- **The tent yard's south fence** moves 2.4 north, from z −730 to −732.4: its two runs either side of the gate,
  their posts and the two corner posts. That's 12 parts. The gate's gap stays where it is, x −329 to −319.
- **The side fences** (x −346 and −290) end at the new line. Their middle posts stay at z −738.5.
- **The path's paving** widens with the fence, from 2 to 4.4. It's 4.20 clear at the panels and 4.08 at the posts.
- **The lawn round the yard** ends at the fence, 2.4 shorter.
- **The two tent pallets by the gate** move 1.8 further into the yard, to z −735.0. Where they stand now they would
  cross the moved fence by about 0.9.

**What stays:**
- the gate's concrete pad (x −329 to −319, z −736 to −730); it now reaches onto the path, 0.12 above it, a small step;
- the yard door's ramp, still on the path in the gate's gap;
- the frame tent, the canvas and its stakes, the north fence, the maple and everything on the warehouse's side.

Nothing comes out.

## 2. Checked on disk (`lune run tools/westbridge-plan/lakeside-yard-path`, all pass)

- the path at least 4 clear all along;
- the frame tent 2.37 from the fence (it was 4.77);
- the pallets 0.92 from the fence, 0.90 from the canvas and 0.78 from its stakes;
- the way in from the gate, between the tent and the pallets, 7.35 wide, as before;
- the pallets beside the gate, not in it, and the maple's ring clear of the fence.

These come from the builder's own numbers, the pallet's from the library's list (4.0 × 2.0 × 3.2). A read-only look
in Studio checks the pallet's real size, the 12 parts, and that nothing else stands on the new paving.

## 3. Gameplay's part, with it

The lawn's mowing jobs (`Config/WorkSites`: `LakesideGrounds` at Level 13, `LakesideYards` at Level 14) cover the
lawn round the yard to z −730. With the move, both first areas end at **z −732.4**, so no grass grows on the new
paving.

The lawn they mow shrinks by 154 of 1,632 square studs (9.4% less), and by 55 of its 368 patches of grass (15%): two whole
rows go. Julie's answer for the Level 14 job (2026-12-28): "lower the pay", $500 and 340 XP to **$470 and 320**, with no path to
wash. The Level 13 job stays at $405 and 280 XP, unless it's timed under 187.5 s; then the figures go to Julie first. Both are on
Gameplay's branch `gameplay/lakeside-fence`, with this branch in it (`Shared.Config.WorkSites` and `Shared.Config.Jobs`).

## 4. In Studio, in the next save's turn

1. `YARD_SHIFT = 2.4` on disk (branch `world/lakeside-yard`, onto main once the save QA is checking is done), so a
   rebuild matches the place.
2. Sync `EventRental` into `ServerStorage.WestbridgeKit` by a checked patch.
3. `require(kit.EventRental).yardPath()`. It moves the 12 fence parts, shortens the two side panels, widens the path
   and trims the lawn, and moves the two pallets. It changes nothing else, and a second run does nothing.
4. **Checks:**
   - nothing new touches anything;
   - the path walked with the widest body;
   - the yard's gate and the canvas reached;
   - no GP_ left.
5. **Pictures** of the path from both ends, and the yard from the gate.
6. **Gameplay's part, the same turn:** both lawn jobs' first area ends at z −732.4 (`Config/WorkSites`), and the Level 14 job's
   new pay (`Config/Jobs`). Then both jobs are timed.
