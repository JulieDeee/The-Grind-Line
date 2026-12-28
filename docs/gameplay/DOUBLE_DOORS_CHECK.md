# Double doors: one prompt (Gameplay, 2026-12-28)

**Status: on the branch `gameplay/double-doors`. Not on main, not in Studio, not for the saves of
2026-12-28.** The cause is still to be shown by replaying it in Studio; then QA's check; then a save.

## What QA met
At Maple Market Westbridge's side door the first tap on Open did nothing and the second, a little longer,
opened it ([MAPLE_MARKET_WALK_QA.md](MAPLE_MARKET_WALK_QA.md), finding 1). World's explanation: each leaf has
its own prompt, Roblox shows one of the two, and a tap is lost if it changes leaf at that moment. Likely, but
not shown yet. The replay also tries the other explanations: a tap that was too short, and a tap where the
prompt had just been.

## The change
Two working doors that are hung at opposite sides, in one line, with free edges at most 0.3 studs apart
(`Shared.Util.DoorPairs`) are one door to `Server.Services.DoorService`:
- one prompt, in the middle of the doorway, that doesn't move with a leaf;
- both leaves open and close together, each the way it's built to swing. Open and Close are always right for
  the whole door, and the guide's way through either leaf is never shut;
- it closes by itself after 12 s as before, and waits while anyone is where either leaf swings;
- held open for someone passing, or for a room being worked in, it's held as one.

A single door does exactly what it did. Builders have nothing to mark. Nothing in the map changes.

| Double doors found in the builders | Gap between the leaves |
|---|---|
| Economy Motors, the front | 0.12 |
| Premier Automotive, the front | 0.12 |
| Maple Market Westbridge, the front and the side | 0.06 |

The replay's first script lists every pair in the built map, so nothing is missed.

## The replay (Gameplay, about 10 minutes, in a Play, nothing saved)
On the simulated iPhone 17 Pro, sideways, before the change goes in:
1. Stand still at the side door's middle: does the shown leaf change by itself, or as the camera turns?
2. Off the middle, taps of 60 to 300 ms: does a short one fail with no change of leaf?
3. Make the leaf change while the finger is down, and just before: is the tap lost?
4. The same taps at a single door, to compare.

Then the same taps with the change in.

## QA's check, before any save
**Double doors** (the four above, on both phones, the usual body and the widest):
- one Open, in the middle, from straight on, from each side and at a slant, inside and out;
- it opens at the first tap, 10 of 10 at the side door, standing, walking up and turning the camera;
- both leaves open and shut together; Close closes both at once;
- walk through the left leaf, the right leaf and the middle; nobody gets stuck between a leaf and a wall, a
  bin, a stand or a rail;
- opening it with someone in front of each leaf: what does it push, and how far? Before, only the tapped
  leaf moved;
- wait inside the swing of the left leaf, then the right: it doesn't shut until you've left.

**Unchanged:** a home's front door, a Main Street shop's (a resident walks in), the Community Center's, a
dealer's inner doors, the event rental's restrooms, the truck stop's restrooms during the restroom job (no
prompt, nobody is stopped) and after it.

**The guide:** a job at each dealer and one that leads into Maple Market Westbridge, once it has any.
