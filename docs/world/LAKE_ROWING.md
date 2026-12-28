# Rowing at Commons Lake: the buoys, the sign and the Row button (World, Level 15)

**Status: AGREED with Transportation & Logistics, on disk only (2026-12-28).** Not in Studio. Transportation & Logistics
rowed its four courses round these buoys and said yes to all nine and to the start, exactly as they are here (section 7).
The positions are final.

Julie's decisions of 2026-12-24 ([ROWING_PLAN.md](../gameplay/ROWING_PLAN.md) section 8):
- nine small buoys, eight just inside the lap and one in the middle, seen at night;
- a "Rowing" sign at the deck;
- the Row button at the deck's far end, out of the run club's way.

Executive Development asked for them on 2026-12-28.

**Checked in Studio's Edit (read only, 2026-12-28):** probes shaped as every new piece were tested against the place without being added to it. None of them touches anything: the shore, the rocks and reeds, the deck, the railing, the willows' leaves, the benches or the lights. The sign stands on the deck's boards.

**Nothing already at the lake moves, the deck's railing included.** Everything here is in its own model,
`Workspace.Westbridge.Commons.Rowing`, so rebuilding the lake (`Commons.build("Lake")`) never takes it away.

| File | What it is |
|---|---|
| `tools/westbridge-build/LakeRowingPlan.luau` | the numbers |
| `tools/westbridge-build/LakeRowing.luau` | the builder |
| `tools/westbridge-plan/lake-rowing.luau` | the checks |
| [westbridge/47-lake-rowing.svg](westbridge/47-lake-rowing.svg) | the picture |

## 1. The lap

**The lap is the longest level oval whose every point keeps the boat's middle 9 from the shore and the deck**
(Transportation & Logistics' rule):
- 99 × 59 round (−114, −596.5), **252.2 round**. That's the lap Gameplay's four courses were worked out from.
- **How it was found:** read in Studio's Edit on 2026-12-28, from a 1-stud map of the open water, with nothing written to the place. The map counts the shore's grass and earth, its rocks and reeds, and the deck.
- **Its north end passes 9.1 off the deck's far railing.** So a boat put in just past the deck is already on the lap.
- **Its closest point to the shore** is at the west end: 8.7 on the map's 1-stud grid, 9.4 by the lake's own sums.

## 2. The nine buoys

**Placing:**
- **Round the lap:** eight at equal distances, 31.5 apart along it, with half a gap either side of the boat's start.
- **Inside it:** each 6 in from the lap, so a boat rowing round them on the lap (10.5 across with its oars out) passes outside with room.
- **Numbering:** clockwise seen from above, from buoy 1 just east of the deck. All four courses begin that way round and finish at buoy 1.
- **The ninth** stands at the lap's middle, for the figure eight.

| Buoy | x | z | From the shore, a rock, a reed or the deck |
|---|---|---|---|
| 1 | −95.91 | −617.78 | 20.2 (the deck) |
| 2 | −73.05 | −604.15 | 17.7 |
| 3 | −77.35 | −584.14 | 26.6 |
| 4 | −103.15 | −573.77 | 17.5 |
| 5 | −132.09 | −575.22 | 21.3 |
| 6 | −154.95 | −588.85 | 16.4 |
| 7 | −150.65 | −608.86 | 19.3 |
| 8 | −124.85 | −619.23 | 19.6 |
| 9, the middle | −114.00 | −596.50 | 38.8 |

**The look:**
- **The shape:** an inflatable racing mark, 1.5 across and 2.45 out of the water. A smooth glossy body with a domed top, and a dark collar where it sits in the water.
- **Colours:** orange round the lap. The middle one is yellow, so it reads as the figure eight's mark.
- **At night:** a reflective band near the top glows a little (Neon), so the buoys show at night without a light of their own. No light is added.
- **Collisions and shadows:** nothing collides, so boats pass through them, and nothing casts a shadow. Four parts a buoy, 36 in all.
- **The next buoy:** Transportation & Logistics' boat code turns its `Band` gold on the rower's own screen only, with an arrow over it, then back to 218, 218, 206. The parts are solid, with no transparency, so a Highlight would draw on them too.
- **How Gameplay finds them:** each buoy is a model `Buoy1` to `Buoy9` with the attribute `Buoy` (1 to 9). The ninth also has `Middle`. Its pivot is at the waterline, at its middle.

## 3. The boat's start and the Row button

**The boat's start** is an invisible `BoatStart` part, the boat's footprint (12.5 × 4.4), at the water's top:
- at (−110, −625.9), on the lap where it crosses the deck's middle line, 9.1 past the deck's end;
- heading along the lap toward buoy 1, east, 93° from north toward east.

Transportation & Logistics took it in place of its own: it gives the oars more room off the deck.

**The Row button's place** is an invisible `RowPoint` part:
- at (−110, 3.2, −636.6): the deck's far end, its middle, 1.35 in from the end railing, at a player's chest;
- Gameplay puts its button there;
- **the run club:** its lake route passes the deck on the lake path, along z −658 (Config/Events), so the button is 21 from it, out of the runners' way.

## 4. The sign

**Where:** a timber post on the deck's west side, just inside its entrance, at (−113.0, −653.3):
- its cap 0.26 clear of the railing;
- 6.3 of the deck's width left beside it to walk;
- 4.7 from the run club's route.

**The board:** on top of the post, 2.4 × 0.9. "Rowing" on both faces, toward the path (north) and down the deck (south). It's in the Commons' civic green with cream serif lettering, as on the loop's markers and the club notice board, under a timber cap.

## 5. The Studio turn (when Executive Development gives one)

1. Sync `LakeRowingPlan` and `LakeRowing` into `ServerStorage.WestbridgeKit` by checked patches.
2. `require(kit.LakeRowing).build()` builds the model in one go (unparented, then parented once).
3. **Checks:**
   - nothing at the lake moved;
   - no new part touches the deck or the railing;
   - the buoys read orange and yellow on the simulated phone, not brown or red;
   - the band shows at night;
   - the sign is readable from the path;
   - no GP_ left, attributes within 50.
4. **Pictures for Julie:** the deck from the path, the lake from the deck's end, a buoy close by day and at night, and the sign.

## 6. Who does what

| Who | What |
|---|---|
| World | the buoys, the sign, the Row button's place, the boat's start offered |
| Transportation & Logistics | the courses, agreed round these buoys; the boat and where it starts; the next buoy's gold band (Config/Boats, BoatController) |
| Gameplay | the button, the courses' rules and their checks |

## 7. Agreed with Transportation & Logistics (2026-12-28)

Transportation & Logistics put these numbers into the boat's own config (Config/Boats) and rowed all four courses round
them with the game's own boat code and a simulated rower. That's on disk, on its branch `transport/rowing`: nobody has
rowed it in Studio yet.

| Course | Line | Nearest shore or deck | An ordinary rower |
|---|---|---|---|
| Two Laps | 513 | 9.4 | about 1:00 |
| Buoy Weave | 698 | 12.5 | about 1:25 |
| Figure Eight | 891 | 9.4 | about 1:48 |
| Four Laps | 998 | 9.4 | about 1:56 |

- **Every course** stays within Julie's 1 to 2 minutes for an ordinary rower.
- **The inset of 6 is right.** Transportation & Logistics' outline of the shore is a little tighter than this page's, so by it the lap comes within 7.9 of the shore at the west end. Its courses pass 5 outside the buoys, a stud inside this lap, and keep 9.4 from the shore everywhere. Nothing here changes.
- **The start** is this page's: (−110, −625.9), heading 93.
- **The numbering** is this page's: clockwise from above, buoy 1 just east of the deck.
- **Until the buoys are built,** each rower's screen draws plain buoys at the same places, so neither side waits for the other.

**Kept as they are, because the rower's screen looks for them** (Config/Boats and BoatController hold the same; tell
Transportation & Logistics before changing any):
- the path `Workspace.Westbridge.Commons.Rowing.Buoys`, with `Buoy1` to `Buoy9`;
- the parts `Body` and `Band` in each;
- the band's colour, 218, 218, 206;
- the nine positions above.
