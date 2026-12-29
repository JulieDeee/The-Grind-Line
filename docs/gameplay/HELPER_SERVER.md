# The helper: how it works

Gameplay, 2026-12-29. On branch `gameplay/helper`, **switched off, not on main, not tried in Studio yet**. The terms are Julie's
(`LEVEL_15_IDEAS.md`, section 2; `HELPER_ROBUX_EXCEPTION_PROPOSAL.md`).

## What it does

- **A third of the work, on whole properties only.** The helper does one patch for every two of the player's, never more than a
  third of a step. When the player stops, so do they.
- **Which third:** of three yards, the third yard. Of four, a third of each lawn, and every third window of each home. Of the
  townhomes' fourteen gardens, every third one. If the player does some of the helper's, the helper takes others.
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

## Still to do

- Try it in Studio on every whole property, time each stop with and without a helper, and try it on a phone.
- The look: `Helper.LOOK` is one of the townspeople, `ManVest`, for now. **Julie sees a picture first.**
- When Dept 12's card should appear: the first time at Level 15, and again from the menu.
