# Phone usability: portrait and landscape (investigation and plan for review)

Written 2026-12-13, after real phone play showed the in-game phone is too small to read in
landscape. Sections 1-7 are the investigation the brief asked for: how the phone works today, the
recommended implementation, the scripts affected, the risks and the effort. **Approved for
implementation on 2026-12-13 as Milestone 7B**, with decisions 1-4 below accepted; progress is in
section 8.

Screenshots: notes folder, `phone-orientation/`.

## 1. What exists today

- **Orientation.** The game is landscape-only. `StarterGui.ScreenOrientation` is
  `LandscapeSensor`, and no script changes `PlayerGui.ScreenOrientation`.
- **Building.** All UI is built by scripts at runtime. StarterGui is empty.
- **The phone is one module,** `PhoneController.luau` (2,387 lines). It owns the frame, home screen,
  calls, Grind Line, Bank, Maps and Contacts.
  - Shopping and Inventory live in `ShopApps.luau`. Community, Garage, Home, Messages and Skills
    each have their own module.
  - All of them draw into one shared app view: a vertical `ScrollingFrame` (`ui.appBody`).
- **One design size, scaled.**
  - The phone is laid out at a fixed **300 × 620** design size, or **300 × 470** "compact" on short
    touch screens. A `UIScale` then fits it to the screen height (`fit()`).
  - Text sizes are fixed design pixels. Of about 280 text sizes across the phone and its apps,
    137 are 11–13 and only 47 are 16 or more.
- **Apps already fit their width.**
  - Cards and rows use `Scale` widths with automatic height: 214 scaled widths, 1 fixed-wide
    frame.
  - The body scrolls vertically.
  - So **a taller phone needs no app changes; a wider one reflows.**
- **Touch versus desktop** is guessed from the last input and `TouchEnabled`. Roblox now recommends
  `UserInputService.PreferredInput` instead.
- **Safe areas.** The phone's ScreenGui uses the default insets (`CoreUISafeInsets`), so it already
  stays clear of the Roblox top bar and notches.

### Why it's small (measured in Studio's device simulator)

| Device (landscape) | Usable height (UI px) | Phone scale | 12 px text shows at | 14 px text shows at |
|---|---:|---:|---:|---:|
| Samsung Galaxy A06 | 280 | 0.56 | 6.7 | 7.9 |
| iPhone 17 Pro | about 304 | 0.61 | 7.4 | 8.6 |
| iPhone 16 Pro Max | about 360 | 0.73 | 8.8 | 10.3 |
| iPad 10th generation | about 762 | 1.20 | 14.4 | 16.8 |

- On a landscape phone, the 470-tall compact design is squeezed into 260–350 UI pixels, so body
  text lands at **7–9 UI pixels**, about half the 16 the brief asks for. The screenshot
  `1-galaxy-a06-landscape-today.jpg` shows the app labels are unreadable.
- **Tablets are fine as they are.**

### What portrait already does (tested, no code changes)

- With the preference set to `Sensor` and the simulator rotated to portrait during play,
  `PlayerGui.CurrentScreenOrientation` reported `Portrait` and the viewport became 359 × 718.
- The existing `fit()` grew the phone from scale 0.56 to **1.04** on the Galaxy A06, because it
  already scales to whichever side limits it.
- So **the main portrait gain needs almost no change to the apps**. What's missing is a true
  full-screen layout: no bezel, the full safe width, nothing showing around it.
- Screenshot: `2-galaxy-a06-portrait-sensor-no-changes.jpg`.
- **The simulator can rotate during a playtest.** `SetOrientationAsync` works from the play client,
  so rotation can be tested in Studio. A real device is still needed.

## 2. Recommended implementation

**One phone, one set of apps, three layouts.**
- The phone keeps a single tree of instances and a single state: open app, tab, scroll position,
  call.
- Rotating only changes the frame's size, the chrome around the app view and the `UIScale`.
- Nothing is rebuilt, so nothing resets, nothing is sent to the server and nothing can pay twice.

| Layout | When | How it looks |
|---|---|---|
| **Desktop** (unchanged) | `PreferredInput` is keyboard and mouse | Today's phone peeking at the bottom right. P or a click raises it. |
| **Landscape phone** (today's, improved) | Touch, landscape | Today's phone, with readable text sizes and an **expand** button. |
| **Landscape expanded** (new, optional) | Touch, landscape, the player taps expand | The phone turned sideways: a slim left rail holds the status, back button and app title, and the app body fills the rest of the screen at a readable scale. |
| **Portrait full-screen** (new) | Touch, the phone open, the device held upright | No bezel. The phone fills the safe area, scaled to the screen's width. The world, HUD and touch controls are hidden behind it. |

### Orientation switching

- **Opening the phone on touch** sets `PlayerGui.ScreenOrientation = Sensor`. Closing it sets
  `LandscapeSensor` again.
- **Layout changes are driven by `PlayerGui.CurrentScreenOrientation`** and the camera's
  `ViewportSize` changes, debounced by about 0.15 s, so a half-turned phone doesn't flap.
- **Closing the phone while held upright:** the game returns to landscape and the player turns the
  device back. This is how every landscape game behaves.
- **Desktop** never changes orientation.
- **Death or respawn while open:** the phone stays (its ScreenGui has `ResetOnSpawn = false`).
  Orientation is reapplied, and touch controls are restored if the phone is closed.

### Sizes (design pixels → UI pixels)

- **Portrait scale = safe width ÷ 300.** That gives 1.20 on a Galaxy A06 (360 wide), 1.34 on an
  iPhone 17 Pro and 1.47 on a 16 Pro Max.
- **Tablets** keep today's phone-shaped panel, with the scale capped at about 1.6. A full-screen
  phone on a tablet would be oversized.
- **A small type ramp** in `Theme` replaces the loose sizes:

  | Role | Design px | A06 portrait | 17 Pro portrait |
  |---|---:|---:|---:|
  | Body (today 12–13) | 14 | 16.8 | 18.8 |
  | Secondary and captions (today 10–11) | 12 | 14.4 | 16.1 |
  | Headings | 17 to 22 | 20 and more | 23 and more |

- **Landscape expanded** uses a scale that puts body text at about 16 UI px: about 1.15 on a
  Galaxy A06. The body shows about three cards at once and scrolls.
- **Today's landscape phone** gets the type ramp too. Its chrome shrinks (smaller status bar, no
  dock in apps), so its scale rises from 0.56 to an estimated 0.65. That's still small, which is why the
  expand button exists.
- **Touch targets:** buttons get at least 44 × 44 *UI* pixels after scaling, where the scale
  allows. Back, tabs, Buy and Accept are checked first.
- **No `TextScaled` shrinking.** Long text wraps, and truncation (18 places today) is replaced with
  wrapping wherever the line matters.

### Safe areas and hidden controls

- **Portrait** keeps `CoreUISafeInsets`: clear of the notch, the Roblox top bar and the home
  indicator. A plain background fills the area outside, so it doesn't look like a frame inside the
  world.
- **While the full-screen or expanded phone is open on touch:**
  - `GuiService.TouchControlsEnabled = false` hides the thumbstick and jump button.
  - The HUD pills, the job card and the phone button are hidden.
  - Everything comes back on close, and on any error path.
  - Desktop is unchanged: the game keeps running behind the phone.

### Things that must not reset (and why they won't)

- **Open app, tab, scroll position:** the same instances are kept. On a width change the scroll
  keeps its relative position.
- **An active job, an incoming call, rewards and transactions:** these are server-side. Rotation
  touches no remotes.
- **The ringing call card** is already part of the phone (`layoutCall`) and gets a portrait
  layout.
- **Movement, the bike and the camera:**
  - The camera is Roblox's, and it re-fits on rotation.
  - Hiding touch controls means a touch player stops moving while the full-screen phone is up
    (the bike rolls to a stop). Decision 3 below.
- **The level-up card** (`UnlockController`) is laid out once when shown. It should wait while the
  full-screen phone is open, as it already does for a ringing call, and re-fit if the screen size
  changes.

### Future apps (Business, Contract Marketplace)

New apps keep the existing contract, written down in `PhoneController`:
- build into the app view at its width (`Scale` widths, automatic height);
- use the type ramp;
- never assume the phone's height.

That's all an app needs to work in every layout.

## 3. Scripts affected

| Script | Change |
|---|---|
| `src/shared/Util/PhoneLayout.luau` (new) | Pure layout rules: which layout for an input, orientation and viewport; the scale; the chrome sizes. No Roblox APIs, so it can be tested in Lune. |
| `src/client/Controllers/PhoneController.luau` | `fit()` uses PhoneLayout. Sets the orientation preference on open and close. Portrait full-screen and landscape expanded chrome, the expand button, hidden touch controls. `PreferredInput` replaces the input guess. The home screen, call card and the four built-in apps (Grind Line, Bank, Maps, Contacts) move to the type ramp. |
| `src/shared/Theme.luau` | The type ramp (text sizes by role). |
| `ShopApps.luau` (Shopping, Inventory), `CommunityApp`, `GarageApp`, `HomeApp`, `MessagesApp`, `SkillsApp` | Text sizes to the ramp; truncation to wrapping; tap targets. No layout rewrites: they already fit their width. |
| `HudController.luau` | Hide its pieces while the full-screen phone is open. |
| `UnlockController.luau` | Wait while the full-screen phone is open; re-fit on a size change. |
| `tests/run.luau` | PhoneLayout tests: each device size and orientation gives the right layout and a body text of at least 16 UI px in portrait. |
| Docs | The testing checklist and the player testing guide (rotation steps). |

**Not affected:** every server script, save data (unless decision 4 adds one setting) and the
existing rewards, jobs and calls.

## 4. Risks

| Risk | How it's handled |
|---|---|
| **Rotation lock.** With iOS portrait lock or Android auto-rotate off, `Sensor` may flip the game to portrait as soon as the phone opens, even held sideways. Studio can't show this. | Physical test first (the first thing in the phone session). If it happens, a "Rotate to portrait" switch on the phone (decision 2) lets those players keep landscape. |
| The switch to `Sensor` and back takes a moment on real devices, and could feel jumpy | Debounced layout; the phone slides as today. Judged on a real phone. |
| Touch controls left hidden after an error or death | They're restored in one place, called on close, on respawn and from a `pcall`-protected path. Tested with respawning. |
| Other screens re-laying out in portrait behind the phone (HUD, job card, navigation arrow) | They're hidden while the full-screen phone is up. The HUD already re-fits on size changes. |
| The level-up card shown mid-rotation | It's held while the full-screen phone is open, and re-fits. |
| Hybrid devices (touch laptops) picking the wrong layout | `PreferredInput`, as Roblox recommends, with the player's last input deciding. |
| Bigger text overflowing in the narrow landscape phone | Wrapping plus automatic heights; checked in every app on the smallest device (Galaxy A06). |
| Long app files (ShopApps is 2,137 lines) changed in many places | Sizes only, one app at a time, with checksums against Studio as usual. |

## 5. Phases and effort

The work is about the size of Milestone 7A, as four phases with the usual checkpoint at the end of
each (tests, Studio checks, save, commit, report).

| Phase | Content | Done when |
|---|---|---|
| **1. Foundation** | PhoneLayout and its tests; `PreferredInput`; `Sensor` on open and `LandscapeSensor` on close; the portrait full-screen phone with safe areas; touch controls and HUD hidden; state kept. | In the simulator, rotating with every app open keeps its state. Body text is 16 or more in portrait on the Galaxy A06 and iPhone 17 Pro. |
| **2. Readability pass** | The type ramp across all 11 apps and the home screen; wrapping; tap targets. The largest phase (Shopping and Inventory alone are 2,137 lines). | Every app checked in portrait and landscape on the Galaxy A06: no clipping, overlap or truncated information. |
| **3. Landscape expanded** | The sideways layout with the rail; the expand button. | Every app readable in landscape expanded on the Galaxy A06 and iPhone 17 Pro. |
| **4. Testing and closeout** | The simulator matrix (Galaxy A06, iPhone 7, iPhone 17 Pro, 16 Pro Max, iPad 10th generation, Galaxy Tab A9, desktop) in both orientations. Rotation during a ringing call, an active job, Shopping, the Bank, a scrolled list, riding and respawning. Guide steps for the phone session. | Claude's checks done. **Physical devices are required before it's marked fully verified.** |

## 6. Where it fits

**Recommended: as Milestone 7B, right after your review of 7A and before Milestone 8.**
- **It shares the phone session.** The player testing guide's phone session hasn't been run yet.
  Doing 7B first means one physical session covers Milestones 7, 7A and 7B, instead of testing the
  small phone now and the new one later.
- **Later milestones add phone screens.** Milestones 8 (social and community) and 9 (skills and
  career) add to the phone, and Westbridge brings Business and Contract Marketplace apps. Building
  them on the type ramp and the layout rules avoids reworking them later.
- **It doesn't touch 7A's systems.** Routes, cargo and pay are server-side. The only overlap is
  hiding the job card while the full-screen phone is up.

## 7. Decisions for you

1. **Approve this plan** as Milestone 7B, before Milestone 8.
2. **A "Rotate to portrait" switch** on the phone, on by default, in case rotation lock misbehaves.
   Recommended. It would be saved like the Vibrate setting: one new setting in save data.
3. **On touch, the full-screen phone stops your character** (the thumbstick is hidden, and a bike
   rolls to a stop). Recommended, since it's how a real phone works. The alternative is keeping
   the thumbstick visible over the portrait phone.
4. **Remember the landscape expand choice** between visits (one more saved setting), or reset it
   each visit. Recommended: remember it.

## 8. Implementation (Milestone 7B)

Approved 2026-12-13 with these decisions: 7B before Milestone 8; one phone with compact landscape,
expanded landscape and full-screen portrait layouts; desktop unchanged; a saved "Rotate to
portrait" setting, on by default (to be confirmed on real devices); the expanded choice remembered;
the full-screen phone stops the character on touch; the open app, tabs and scroll position kept
through rotation.

### Phase 1: Foundation (done 2026-12-13)

**Built**
- **`src/shared/Util/PhoneLayout.luau` (new):** the layout rules, pure Luau.
  - Desktop: unchanged (300 × 620, today's scale).
  - Tablet: a short side of 500 UI px or more. Today's panel, scale capped at 1.6, never turned
    upright.
  - Landscape: today's sideways phone.
  - Expanded: scale 4/3 (12 px design text shows at 16), or less on screens under 200 design px
    high.
  - Portrait: scale = the larger of width ÷ 300 and 4/3 (but never narrower than 260 design px),
    filling the safe area. Short upright phones drop the big clock, as the short phone does.
- **`PhoneController`:**
  - `PreferredInput` decides touch or desktop (Roblox's recommendation), replacing the
    last-input guess.
  - **Orientation.** Opening the phone on a touch phone with "Rotate to portrait" on sets
    `Sensor`; closing it sets `LandscapeSensor`. A phone raised by an **incoming call never
    changes the orientation**: the call is answered the way the device is held.
  - **Re-layout on screen changes** is debounced by 0.15 s. Only sizes, positions and visibility
    change: no instance is rebuilt, nothing is sent to the server. The app body's scroll position
    is kept as a fraction of its length.
  - **Full-screen phone (Portrait and Expanded):** no bezel, corners, side switch or notch.
    - A new `PhoneBackdrop` ScreenGui (display order 9, no insets) covers the world, the HUD and
      the level-up card edge to edge, and takes stray touches so the camera doesn't move.
    - `GuiService.TouchControlsEnabled` is off while it's up. Roblox's ControlModule then disables
      the touch controller, so the character stops; a bike stays ridden. It comes back on close and
      after a respawn.
  - **New controls:**
    - Portrait: rotation and close buttons in the status bar.
    - Expanded: a left rail with back, the app icon and name, Smaller, home and close. The
      expanded home screen has the Bank widget on the left, the apps in as many columns as fit
      (6 on a Galaxy A06), and Smaller, rotation and close under the widget.
    - Landscape: two chips beside the phone, "🔍 Bigger phone" and "🔄 Rotate: On/Off", at
      44 screen px tall.
  - Turning rotation off from the upright phone also turns on the expanded phone, so the
    sideways phone is readable straight away.
  - **The call screen** has three layouts:
    - tall;
    - short, now with the caller's words whenever they fit (so they show in portrait on a
      Galaxy A06);
    - wide: three columns (caller, job, Decline and Answer) for the expanded phone.
  - **The home app grid** is now a padded ScrollingFrame. On desktop and on today's touch phone
    it doesn't scroll and looks the same as before.
  - **`PhoneController.IsFullScreen()` and `FullScreenChanged`** are new, and the Phone
    ScreenGui has a `FullScreen` attribute.
- **Saved settings:** `Settings.RotatePortrait` (default on) and `Settings.PhoneExpanded`
  (default off), in the save template. Old saves get them through Reconcile. They are accepted by
  `SetSetting` and published as player attributes, like Vibrate.
- **Notices held while the full-screen phone is up:**
  - The level-up card waits, as it does for a ringing call.
  - Achievement notices queue until the phone goes down.
  - A card already on screen is covered and is still there when the phone closes.
- **Tests:** 7 new PhoneLayout tests: every device's layout; body text of at least 16 px upright
  and expanded; the tablet cap; when the screen may turn upright; the grid columns. 235 passed,
  0 failed.

**Checked in Studio** (Galaxy A06, then iPhone 17 Pro, in the device simulator; screenshots in the
notes folder, `phone-orientation/7b-phase1/`):

| Check | Result |
|---|---|
| Touch is detected (`PreferredInput` Touch); the sideways phone shows its chips | ✅ |
| Opening sets `Sensor`; rotating to portrait gives the full-screen phone (A06: 269 × 495 design, scale 1.333, 12 px text at 16.0; iPhone 17 Pro: 300 × 538, scale 1.337) | ✅ |
| Backdrop on, touch controls off while full-screen; both restored on close | ✅ |
| A call arriving while upright shows in portrait with the caller's words; rotating mid-call keeps it ringing in the sideways layout | ✅ |
| "Bigger phone": the expanded app (rail) and home (6 × 2 grid, all 11 apps); the wide call screen; answering it closes the phone and starts the job | ✅ |
| The setting is remembered: reopening went straight to the expanded phone on Grind Line | ✅ |
| Rotating with Grind Line scrolled halfway: same app, same position (0.50 → 0.50) in both directions; the job stayed active throughout | ✅ |
| Rotation off from the upright phone: the simulator turned back to landscape on its own, the expanded phone came up, and both settings were saved | ✅ |
| A respawn with the full-screen phone open: the phone stays, touch controls stay off until it closes, then come back | ✅ |
| Desktop: same size, scale and icon positions as before (first icon at the same screen pixel), no grid scrolling | ✅ |
| Console: no errors | ✅ |

**Not yet checked (later phases or real devices)**
- Text in the apps is still today's sizes. On the upright and expanded phone, 12 px body text
  shows at 16, but 10–11 px captions show at 13–15. Phase 2 raises them.
- Some text is still truncated, for example a long job name on the wide call card. Phase 2 makes
  it wrap.
- The character stopping relies on Roblox's ControlModule. Its source was read in Studio: touch
  controls disabled with touch input means the touch controller is disabled. It still needs a
  thumbstick test on a real phone, as do rotation lock and the feel of switching orientation.
- Place saved (version 435).

### Phase 2: Readability (done 2026-12-13)

**Built**
- **Text sizes.** No text in the phone or its apps is below 12 design px any more. That is 16 px on
  screen in the upright and bigger sideways phone.
  - Before this, captions and tags used 9–11 design px, or 12–15 px on screen. About 40 places
    across the phone and the seven app files were raised.
  - The sizes are named in `PhoneLayout.TEXT` (`Theme.PhoneText`): Min 12, Body 13, Title 15,
    Heading 18, Display 22. New apps (Business, the Contract Marketplace) use them.
  - A new test fails if any literal phone text size drops below Min (about 280 sizes checked).
- **No more cut-off text; it wraps instead and its row grows:**
  - card titles;
  - contact rows (name, place and history);
  - Garage facts;
  - the Home app's room rows;
  - the Skills app's work-history lines;
  - the name on Shopping's purchase sheet;
  - the job's name on the call card. The card grows by one line only when the name needs it,
    which TextService measures. In the wide call layout the tier tag gives way, so "Full Grounds
    Gardening" fits on one line.
- **Kept on purpose:**
  - Message previews in the inbox still stop at two lines with "…"; opening the message shows all
    of it.
  - Filter pills and tab labels are short fixed words.
- **Bigger tap areas:**
  - the bell in the status bar: 36 design px, 48 on screen;
  - "Call back": 98 × 34;
  - the on-duty switch: 56 × 32;
  - the home bar's tap strip: 26 tall.
- **Notices wait during a call.** A toast that arrives while a call rings (a new message, say)
  waits until the call is answered or declined, instead of covering Decline and Answer. The
  player's own bell tap still answers at once.

**Checked in Studio** (Galaxy A06; every app opened by tapping its icon; every visible text
measured; screenshots in `phone-orientation/7b-phase2/`):

| Check | Result |
|---|---|
| Upright: all 11 apps, smallest text on screen | 16.0 px in every app ✅ |
| Bigger sideways phone: all 11 apps, smallest text on screen | 16.0 px in every app ✅ |
| Cut-off text: upright and bigger sideways | none (only the inbox previews, by design) ✅ |
| A long contact place and history wrap; the row grows from 91 to 112 px | ✅ |
| Call card, upright, "Full Grounds Gardening": two lines, the card grows, the buttons are clear | ✅ |
| Wide call card: the same name on one line | ✅ |
| A message arriving mid-call: no toast until Decline, then it shows | ✅ |
| Compact sideways phone (Shopping): product cards and badges lay out as before | ✅ |
| Console: no errors | ✅ |
| Tests: 236 passed, 0 failed; stylua and selene clean | ✅ |

**Known and accepted**
- The Home app's floor plan has small tap spots (a 20 × 27 px rug, for example). The list of
  places under the plan opens the same pieces with full-size rows, so the plan was left as a map.
- **Desktop:** the layout and positions are unchanged, but the captions that were 9–11 px are now
  12, about a pixel bigger on a monitor. This is the one visible desktop change; it isn't a
  redesign.
- **Saving in Studio:** Studio has no API access here, so player data (the level, the saved
  settings) starts fresh in each playtest. The two phone settings are saved by the same code path
  as Vibrate. Whether they survive a rejoin needs a check in the live game.
- Place saved (version 439).

### Phase 3: The bigger sideways phone (done 2026-12-13)

Most of this was built in Phase 1: the expanded layout, its left rail, the expanded home screen
and the wide call screen. This phase checked it on a second phone and fixed what that turned up.

- **Checked on the iPhone 17 Pro** (750 × 323, 562 × 242 design px at 4/3): all 11 apps opened by
  tapping. The smallest text is 16.0 px in every app, with nothing cut off and no small buttons.
  The rail's back, Smaller, home and ✕ are 53–58 px on screen. The home screen fits 6 × 2 apps.
- **Fixed: the chips covered the HUD.** "Bigger phone" and "Rotate" sat beside the top of the
  phone, over the HUD's level and XP pill (a Phase 1 note, worse on the 17 Pro). They now sit
  beside the bottom of the phone. That is clear of the cash, level and star pills, and of the
  thumbstick (A06: chips from x 138, the stick ends at about 125).
- No other rail changes: it already met the size rules, and the brief asks for no cosmetic polish.

### Phase 4: Testing and closeout (done 2026-12-13)

**Device matrix** (Studio device simulator, the phone open on the home screen; "min" is the
smallest text on screen):

| Device | Sideways | Bigger sideways | Upright |
|---|---|---|---|
| iPhone 7 (666 × 316) | phone, 0.64, chips | full, 1.33, 16.0 px | full, 1.33, 16.0 px |
| Galaxy A06 (705 × 280) | phone, 0.56, chips | full, 1.33, 16.0 px | full, 1.33, 16.0 px |
| iPhone 17 Pro (750 × 323) | phone, 0.65, chips | full, 1.33, 16.0 px | full, 1.34, 16.0 px |
| iPhone 16 Pro Max (830 × 381) | phone, 0.78, chips | full, 1.33, 16.0 px | full, 1.46, 17.6 px |
| iPad 10th gen (1179 × 761) | panel, 1.20, 14.4 px | (no chips: a tablet) | stays sideways (panel 1.60) |
| Galaxy Tab A9 (1339 × 740) | panel, 1.17, 14.0 px | (no chips) | stays sideways (panel 1.60) |
| Desktop (1736 × 683) | unchanged: 0.815, same icon positions | — | — |

The phone frame was fully on screen in every case. A phone asks for `Sensor` while the phone is
open; a tablet always asks for `LandscapeSensor`.

**Screenshots** (notes folder, `phone-orientation/7b-final/`):
- Galaxy A06 and iPhone 17 Pro: compact sideways (with the chips), bigger sideways (app and home)
  and upright home. The A06 also has an upright app.
- Desktop: a call, unchanged.

**Documents:**
- [MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md) has a new Part K and real-phone rows 5.8
  to 5.12.
- [PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md) session 3 now starts with part R, the
  rotation and rotation-lock test, to be done first.

**Checks:**
- 236 Lune tests passed, 0 failed.
- stylua is clean; selene shows only the old Apartment shadowing warning.
- Disk and Studio checksums matched before every playtest.
- No script errors in the console.
- Place saved (version 440).

### Closeout

**Status:** Milestone 7B is development complete. Physical-device verification is still open
(checklist rows 5.8 to 5.12), and Milestone 8 waits for your review of this report.

**Deviations from the approved plan:**
1. **Desktop text.** The layout is unchanged, but captions that were 9–11 px are now 12, about one
   pixel bigger on a monitor. This was the simplest way to meet the 16 px floor on the full-screen
   phone with one set of apps.
2. **Tablets** keep the sideways panel at 14.0–14.4 px: 16 px would not fit the panel's height.
   They get no "Bigger phone" and never turn upright, as the plan said.
3. **The chips moved** beside the bottom of the phone (Phase 3), not beside the top as first built.

**Outstanding (needs real phones or the published game):**
- How rotation and the rotation lock behave on a real Android phone and iPhone. The "Rotate to
  portrait" default (on) is provisional until this is reported.
  - If a phone with rotation lock on stays sideways, the player still gets a readable bigger phone
    from the "Bigger phone" chip.
  - **Fallback if rotation misbehaves:** default Rotate to off. Phones then open the bigger sideways
    phone on first use. That is a one-line default change in `Template.luau` and needs no other
    code.
- That the thumbstick and jump button don't move the character on a real touch screen while the
  full-screen phone is up.
- Comfort reading at arm's length, and reaching Answer and Decline by hand.
- That the two settings persist after a rejoin. Studio doesn't save.

**For later milestones** (Business, the Contract Marketplace, bank accounts, reports, employees,
agreements, fleets, real estate): nothing was built for them, but the phone is ready.
- A new app builds into `appBody` at whatever width it's given.
- It uses `PhoneLayout.TEXT` sizes and the 44 px touch rule.
- It gets the portrait, compact and bigger layouts, rotation and scroll keeping without extra code.
- The grid scrolls, so more apps fit.
