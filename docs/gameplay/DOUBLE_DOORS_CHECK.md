# Double doors: one prompt (Gameplay, 2026-12-28)

**Status: the replay showed the cause (2026-12-28, 09:00), so the change is on main and in Studio (version
155, turn 4), not saved.** Next: QA's check below.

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

## What the replay showed
At the side door, about 4 studs out, version 154's doors, real clicks on the prompt (default screen):
- The shown leaf changes when the player or the camera moves about a stud across the middle. The two prompts are
  71 px apart on screen, and each is 135 px wide, so they overlap.
- **When it changes, the old prompt stays on screen for about a quarter of a second while it fades, and its
  button still takes the tap, but it no longer opens anything.** Taps 0.01, 0.01 and 0.14 s after a change were
  all lost; one 0.5 s after it opened the door. Swaying 0.6 studs each way, 3 of 8 taps were lost: one this way,
  two because the prompt had moved out from under the finger.
- The tap's length isn't it: on the default screen the prompt opens as the finger goes down.
- With one prompt: the same moments, 4 of 4 opened or closed the doors; swaying, 9 of 9. Both leaves open and
  close together, and both shut by themselves. In the built map: 94 working doors, 86 with a prompt of their own as
  before and the 4 pairs above.

Not looked at: the simulated phone (its prompts were neither drawn nor tapped in item 20), a single door as the
control, and walking through.

## The replay as planned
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
