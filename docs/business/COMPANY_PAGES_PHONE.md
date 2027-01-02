# The company's pages on the phone: what's built, and what they need from the server

Department 12, 2026-12-31. **Julie approved the nine sheets, the callers' lines and the ready names so far, and looks again in the
game before it opens** (`docs/world/APPROVALS_2026-12-31.md`, item 16). They're built on the branch `phone/business-pages`,
**switched off**: nothing shows until `Levels.COMPANIES` is true, and that switch doesn't exist yet. Nothing here has been in Studio.
The words and the examples are Department 05's (`COMPANY_PAGES.md`); the server's steps are in `COMPANY_STEP_1.md`.

**Pictures** (not in git): `captures/business-pages-phone-2026-12-31/`. Sheets 1 to 9 are the approved ones. Sheet 9 has Julie's
shares of 2027-01-01 (`APPROVALS_2027-01-01.md`, item 6): 25% of the extra stop for the employee who finishes it, 75% for the company.
In its example a $220 stop pays $55 in wages. Until then it had 40% and 60%. It also has the people to hire, Ben, Nora and Ruth
(item 15): in the drawing their faces are cut from a picture of the game. Sheet 10 is new: the small cards the pages needed once they worked, with words Julie hasn't seen.
Drawn from the game's own files at five sizes: the usual phone, the bigger phone sideways and upright, a computer, and the two
smallest phones (568×262 and 320×510).

## What's built

| File | What it does |
|---|---|
| `Util/CompanyPages` (new) | Turns the server's view into each page's words. No price, level, pay or district name is typed in it (a test checks) |
| `Phone/BusinessView` (new) | Draws the cards at the desks, the Business app and the license |
| `Controllers/BusinessApp` (new) | Mr. Langford's call, the desks, typing a name, the app's taps, the license. One request at a time |
| `Config/Apps` | The twelfth app, only with the switch on. It isn't on the home screen before its level (`notBefore`) |
| `Controllers/PhoneController` | Starts the app and leaves it off the home screen before its level. The driving call strip is untouched |
| `Controllers/PropertyApp` | A stop of the player's own company gets its card in the Grind Line app from `BusinessApp.stopCard` |
| `Controllers/HudController` | The company's name on the job card and on the reward, left out where it doesn't fit; `HudController.Say` for a short notice |
| `Phone/CallPage` | Two lines under the green button; a long call is tighter on the two smallest phones only |
| `Phone/WalletView` | "Job, Long Lawn Company" under a job's payment; the company's own payments get 📈 and a capital |

Tests: `tests/companypages.luau`, on a pretend phone (`companyphone`). Since 2026-12-31 they run on the game's own `CompanyService` (`companyserver`), in place of the stand-in the pages were drawn on. All 32 pass.
Only the jobs themselves are pretended there; `tests/company.luau` has the real ones.

## What the server has to send (Gameplay)

Beyond what `COMPANY_STEP_1.md` already lists. The pages are built for exactly this, and **Gameplay says it works as written** (2026-12-31):

- **The switch and the three remotes:** `Levels.COMPANIES`, `GetCompany`, `CompanyAct`, `CompanyUpdate`.
- **Places:** `places = { desk = { name, at = {x, y, z}, radius }, unit = {…} }`, the unit being theirs or a free one. `unit.street`.
- **The company:** `company.since`; `finished = { { id, name, npcId, times } }`; `kinds[i].firstName`; `ready[i].kind`.
- **Contracts:** `visitName` and `next`; an offer's visits have a `name` only when they differ. The next stop follows by itself.
- **Events on `CompanyUpdate`:** `("Call", view, { npcId, line })`, with nothing when it's over; `("Desk", view, { desk, unit?, says?, at?, near? })`
  for "Registration", "Contracts" and "Unit"; `("Registered", view)`; `("Finished", view, { name, npcId, pay })`.
- **On the job:** `company` in `JobUpdate`'s info and in `JobReward`; `JobCommand "Later"` for a visit's stop too.
- **The Wallet's lines:** "Job, <company>: <job>", "Company: registration", "Company: the unit". The server puts today's name in when it sends
  the list, so after a rename the older lines show the new name.
- **Before the save has loaded** `GetCompany` answers nil; `("State", view)` follows by itself. `pay` in "Finished" is all the visits, without tips.
- **The achievement** `FirstCompany`, with the server's part and not before home buying's Turn 1. Its medal's upload still needs Julie's own yes.
- **When Mr. Langford rings** (Transportation & Logistics, 2026-12-31): by Mr. Lockwood's rules in `PropertyService.callIfDue`. Only when an
  ordinary call is about to ring, so rowing, a course or an event holds it; never while the player is seated or riding; and never over a
  customer's call, because the phone tries again only after driving or riding.

Reviewed: Transportation & Logistics said yes to `PhoneController` and `CallPage`, and Gameplay to `HudController` after Turn 1 (both 2026-12-31).
If Studio's `PhoneController` still isn't main's by then, its changed lines go to Transportation & Logistics first.

## Words that aren't in the approved set

Department 12's, on sheet 10 where they have a card. Julie sees them with the rest before it opens.

- **Changing the kind:** "Change the kind", "It's free. Your name, your unit, your books and your customers stay.", "Your kind now",
  "Between contracts", "Your company's kind is Property Care now".
- **Two contracts offered:** "Two to choose from", "Which one would you like to look at?", "From", "Look at it".
- **At the contracts desk with one open:** "Visit 1 is ready", "Visit 2 after 3 more jobs", "This visit", "Later", "OK".
- **Before there's a company:** "Register your company first, at the registration desk", "You already have a unit".
- **While something happens:** "Checking the name…", "One moment…", "The next stop comes up in a moment.", "Finish this job first",
  "Signed! Ready after 3 more jobs.", "Follow the gold trail to the Enterprise Center".

Shortened or added while drawing, and on the approved sheets: "You're paid at every stop, and tips are extra."; "3 visits, 8 stops · $2,035";
"Choose"; "Type or pick a name"; "Pick another name"; "Everybody you work for gets a card here."; "Grounds Care. No rent and no bills.";
"Your company"; "Or pick one"; "Business License", "Registered", "Owner"; "Somebody to work with you"; "Finished once".

The smallest phone, held sideways, leaves out: the kinds' sentence, their note and "Not now" (the X is the way out), "Or pick one", and
part of the contract's note. "You're open for business!" is left out over the license on every phone held sideways; the medal's notice says it.

## The Business icons (item 18)

- **The 23 packs:** cut to 512×512 with `tools/iconpacks/Cut-SingleIcons.ps1`; all 23 cut clean. Uploaded on 2026-12-31 with Julie's yes,
  all approved by Roblox. Their ids are in `Config/IconPacks` and `docs/gameplay/ICON_PACKS.md`. The packs' pages in Shopping show them only once the switch is on.
- **Standard's:** a plain white rising chart on blue, added to `tools/iconpacks/standard-icons.js`, the same drawing the other eleven come from.
  **Julie approved it on 2027-01-01** (`APPROVALS_2027-01-01.md`, item 16), on the sheet that shows it
  (`captures/business-icons-2026-12-31/the-plain-one-for-standard.png`). **Not uploaded yet:** the icon is a file of its own, 512×512, and it
  has to be copied into `assets/Icon Packs/sliced/Standard` first, the folder Studio may upload from. That copy waits for Julie's yes.
- `metallic_business.png` isn't used and isn't uploaded.

## An employee's job gives the player its full XP (Level 18)

Julie, 2027-01-01 (`APPROVALS_2027-01-01.md`, item 11): "full xp for employee work too". The pay stays 25% and 75%.

- **Nothing on the pages said otherwise.** No built page, sheet or approved line mentions XP, and no visit's total shows any.
- **What the pages need from the server** (Department 12's proposal to Gameplay, not agreed yet): `xp`, a whole number, beside each
  employee's `kept`. It goes in the visit that's begun and in what's sent at the visit's end (`noted.team`, `COMPANY_HIRING.md` section 10).
  The phone shows it as sent and never works it out.
- **`JobReward.xp` stays the player's own stop's.** The employee's XP is given in the same save update, before `JobReward` is sent, so
  `leveledUp` counts both and one level-up card follows.
- **Where the player sees it: new words, for Julie, not built.** Without them the level bar goes up by more than the reward card says.
  At a visit's end, on two lines: "Ben finished Commons Flower Beds" and "$210 for the company · +205 XP".
- **Why two lines:** on one line, as planned, 37 of the 72 jobs an employee can get would be too wide for the smallest phone held
  sideways, and 7 for an iPhone 7. Even without the XP, 5 are too wide for the smallest. The notice under the job card holds one line
  today, so it has to learn two when this is built.

## Left to do

- Standard's own icon: Julie's yes to the copy, the upload, its id.
- Gameplay's server, then the pages against it.
- The team's pages (Level 18) are drawn, not wired: hiring isn't part of the first step. No built page names the shares; when the
  recruitment desk's page is built, "Keeps 25% of what that stop pays. The company keeps 75%." takes both figures from the server's config.
  The people are **Ben** (navy hoodie), **Nora** (mustard cardigan) and **Ruth** (rust jacket); the helper is the man in the green vest
  (item 15). Their faces can be drawn live from the townspeople's own figures, so no picture has to be uploaded.
- `Phone/PropertyView`, bigger phone held sideways: a long property's name comes close to its price (15 points left).
- To look at in Studio: the last stop's reward on the smallest phone, with a long company name on its own line and a job name on two. By the
  sums it reaches about 15 points into the top bar (about 9 today, at a whole property's last stop), in the middle, clear of Roblox's buttons.
- In Studio at all sizes, then on a real phone, before it opens. In Studio, home buying's Turn 1 comes first.
