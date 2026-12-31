# The helper: how it works

Gameplay, 2026-12-30. On main and in Studio, **switched off**. Tried in Studio on every whole property (times below). The terms are Julie's
(`LEVEL_15_IDEAS.md`, section 2; `HELPER_ROBUX_EXCEPTION_PROPOSAL.md`).

## What it does

- **A third of the work, on whole properties only.** The helper does one patch for every two of the player's, never more than a
  third of a step. When the player stops, the helper finishes what they owe (a few seconds) and waits.
- **Which third** (`HelperWork.mine`): of a few homes, whole homes from the end away from the player, and part of the next. Of one
  lawn, its far end. Of nine or more places (the townhomes' gardens), every third one. If the player does some of the helper's,
  the helper takes others.
- **How they move:** walking at 7, working at up to 12, running at 16 when far behind. They stand only on the lawn or path with a
  clear line to the work, go round people, and go through doors and up steps the way the guide does.
- **Pay, XP and tip don't change.** Their patches count as the player's own (`JobService.help`). The least time a stop can take
  stays as it is.
- **The guide leaves their part to them:** the gold trail and the pin lead to it last. Nothing is closed to the player.
- **They come when the work starts and leave when it ends**: finished, quit, or the player gone. A stop put aside on the way
  never had one. Coming back to a stop starts it from the beginning, with the helper.
- **Two players at neighboring stops** each have their own, on their own job.
- **Saved:** only that they were hired (`data.Helper = { HiredAt }`), once and for good. Nothing is written while the switch is
  off.

## The switch

`Helper.OPEN` in `src/shared/Config/Helper.luau`, **false**. It also needs Level 15 (`Levels.LEVEL_15`), because a helper only
works on whole properties.

**A tester's trial helper** needs Level 15's switch only: "Test saves", then "Trial helper". It lasts until the player leaves,
costs nothing and never touches a save.

## For the phone (Department 12)

- `GetHelper:InvokeServer()` returns `{ open, have, offer, robux, cash }`, or `{ open = false }` while it's off. `offer` is
  `"Robux"` (Levels 15 and 16), `"Cash"` (from 17), `"Have"`, or nil below 15. `HelperView.words(offer, …)` takes the same words.
- `HelperUpdate` sends the same after a hire and after each finished job (a new level may change the offer).
- `HelperAct:InvokeServer("Hire")` hires for cash, from Level 17. It returns `{ ok, reason?, message? }`: `Closed`, `Have`,
  `Level`, `Cash` or `Busy`.
- **There is no Robux route yet.** "Hire" at Levels 15 and 16 answers `Level`.

## The product, later

There is no product, no product id and no purchase prompt. `HelperService.bought(player)` is the one place for it: the game's only
`ProcessReceipt` (`WallpaperService`) calls it for the helper's receipts and answers `PurchaseGranted` only when it returns
true. It grants whatever the player's level is by then.

## Tried in Studio (2026-12-30, Level 15 switched on for each Play)

How the switch was put on: `LEVEL_15` was set to true **in Edit**, the Play started, and the line put back to false in Edit while the Play
ran: about 25 seconds each time, read back at 6596 / 2143036722, nothing saved in between. (These notes first said "inside each Play
only"; that wasn't exact.) `Boats.OPEN` stayed off.

Every whole property was played with and without the helper by the same test player. **Pay, XP and tip were as approved every
time.** The helper takes 11 to 38% off a stop's time.

| Stop | Pay / XP | Without | With a helper (each run) |
|---|---|---|---|
| WillowYardsOneToThree | $315 / 225 | 159.5 s | 118.5 to 139.0 s (5 runs) |
| WillowYardsFourToSix | $250 / 185 | 135.3 s | 97.3 to 111.4 s (5 runs) |
| WillowYardsSevenToNine | $280 / 205 | 147.9 s | 105.4 to 121.5 s (8 runs) |
| OakLaneYards | $440 / 245 | 246.4 s | 190.2, 203.5 s |
| BirchCourtYards | $440 / 245 | 239.7 s | 201.2 s |
| LindenCourtyard | $315 / 225 | 151.8 s | 111.5 s |
| LindenBeds | $250 / 185 | 134.3 s | 83.6 s |
| LindenParking | $220 / 165 | 109.0 s | 94.5, 96.7 s |
| TownhomeLawn | $155 / 130 | 82.6 s | 57.1 to 62.0 s (3 runs) |
| TownhomeGardens | $250 / 185 | 163.2 s | 104.9 s |

- **Works only while the player does:** with the player held still, the helper was idle within about 6 seconds, and went on when
  the player did.
- **Ordinary jobs:** Mr. Alvarez's lawn and leaves with a hired helper: no helper came, and they paid as usual.
- **Quitting, "Carry on later" and carrying on:** the helper goes within 3 seconds, the property stays open, and the stop starts
  again from the beginning with the helper back.
- **The player leaving mid-stop:** the helper is gone within 3 seconds, with no errors.
- **The cash hire** (switched on for one Play, from Level 15 there): refused below the level and at $14,999; at $16,000 it took
  $15,000 once and was written to the save; a second hire was refused and cost nothing.
- **The testers' button** on the simulated iPhone 17 Pro, held sideways: on and off by tapping, and the helper came.
- **Fixed on the way:** a walk over a roof, a mower through a railing, stops in tree trunks, and a stop inside a house. After the
  fixes: 8 brushes with a parked car or porch column in 3,252 looks, none indoors or in a tree.

**Not tried:** a real phone, two real players side by side, and leaving and coming back with a real save (the tests cover the last
two; Studio's saves are only kept in memory).

## The look

`Helper.LOOK` is one of the townspeople, `ManVest`, for now: green work vest, rolled sleeves, khaki trousers. **Julie's choice is still
to come.** Nothing was generated or uploaded. Pictures are in `captures/helper-look-2026-12-30/`: five townspeople to choose from, and
three of the helper at work.

The hands were looked at with every tool. Trowel, litter bag, pressure washer, blower and window pole sit right. The mower's bar is at
hand height, as for a player. The watering can hangs a little under the fingers, exactly as it does for a player.

## Still to do

- Julie's choice of the look, then the product with its name and description, then the purchase prompt.
- When Dept 12's card should appear: the first time at Level 15, and again from the menu.
- A try on Julie's phone, with the trial helper, once Level 15 is switched on.
