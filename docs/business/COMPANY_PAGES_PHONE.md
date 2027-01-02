# The company's pages on the phone: what's built, and what they need from the server

Department 12, 2026-12-31. **Julie approved the nine sheets, the callers' lines and the ready names so far, and looks again in the
game before it opens** (`docs/world/APPROVALS_2026-12-31.md`, item 16). They're built on the branch `phone/business-pages`,
**switched off**: nothing shows until `Levels.COMPANIES` is true, and that switch doesn't exist yet. Nothing here has been in Studio.
The words and the examples are Department 05's (`COMPANY_PAGES.md`); the server's steps are in `COMPANY_STEP_1.md`.

**Pictures** (not in git): `captures/business-pages-phone-2026-12-31/`. Sheets 1 to 9 are the approved ones. Sheet 9 has Julie's
shares of 2027-01-01 (`APPROVALS_2027-01-01.md`, item 6): 25% of the extra stop for the employee who finishes it, 75% for the company.
Since 2027-01-02 it's drawn from the working pages, with Ben, Nora and Ruth
(item 15): in the drawing their faces are cut from a picture of the game. Sheet 10 is new: the small cards the pages needed once they worked, with words Julie hasn't seen.
Drawn from the game's own files at five sizes: the usual phone, the bigger phone sideways and upright, a computer, and the two
smallest phones (568×262 and 320×510).

## What's built

| File | What it does |
|---|---|
| `Util/CompanyPages` (new) | Turns the server's view into each page's words. No price, level, pay or district name is typed in it (a test checks) |
| `Phone/BusinessView` (new) | Draws the cards at the desks, the Business app and the license |
| `Phone/FaceView` (new) | (Level 18) An employee's round picture, live from the townsperson's own figure |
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
- **Two contracts open, from Level 19 (2027-01-02):** one visit at a time (Executive Development). While one's is under way, put aside too, the
  other's card says "Finish this visit first" in the button's place, the server's own words. The desk shows the one under way. A contract
  signed meanwhile gets "Signed!" alone, since its first visit isn't ready yet.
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
- **What the pages need from the server** (Department 12's proposal to Gameplay): `xp`, a whole number, beside each
  employee's `kept`. It goes in the visit that's begun and in what's sent at the visit's end (`noted.team`, `COMPANY_HIRING.md` section 10).
  The phone shows it as sent and never works it out.
- **`JobReward.xp` stays the player's own stop's.** The employee's XP is given in the same save update, before `JobReward` is sent, so
  `leveledUp` counts both and one level-up card follows.
- **Where the player sees it:** Julie approved the words (item 18). Without them the level bar would go up by more than the reward card says.
  At a visit's end, on two lines: "Ben finished Commons Flower Beds" and "$210 for the company · +205 XP".
- **Why two lines:** on one line, as planned, 37 of the 72 jobs an employee can get would be too wide for the smallest phone held
  sideways, and 7 for an iPhone 7. Even without the XP, 5 are too wide for the smallest.

## Hiring and the team (Level 18): built, switched off

Julie approved the words on 2027-01-01 (`APPROVALS_2027-01-01.md`, item 18; `WORDS_FOR_JULIE_LEVEL_18.md`, sections A to C). Built on
2027-01-02 from `COMPANY_HIRING.md`. **Nothing of it shows** with `Levels.COMPANIES` off, and none of it with the switch on until the server
sends `team`: with today's server the app keeps its three tabs, and nothing says "hire". Nothing here has been in Studio.

**What there is now**

- **The jobs board's card:** the three people, a tap picks one, "Hire for $2,500", then "Are you sure?". It says why not in the button's place,
  and the server's own "no" in red under the three. Somebody who's there already is marked "Works for you". For a place that's paid for:
  "Nothing to pay. This place is already yours." and "Pick Nora", with no second question.
- **Team, the fourth tab,** between Contracts and Books: who works there, what they brought in, and "Let Ben go" behind a tap on them, with the
  question. During a visit it says "Finish this visit first".
- **Company:** "You can hire somebody now" · Show me the way, once there's a place to fill and the cash for it, and nothing more urgent
  (a visit that's ready, a contract to sign, the unit). From 20 once more for the second.
- **Contracts:** "Ben does one more stop" before a visit; during it "Commons Flower Beds, for Ms. Tran" and "$210 for the company · Working
  while you do". "Leave the rest" and "End the contract" add "Ben's stop ends too, unpaid."
- **Notices:** "Ben's stop: …" as a visit starts, 0.8 seconds after the job card has come (it puts away what's there). At its end the two lines,
  3.6 seconds later, when the last stop's own card has gone. On the open phone the second one wraps instead. For the two lines
  `HudController`'s notice is 58 high instead of 40 and stays 5 seconds instead of 3.5. With one line it's as it was.
- **Books:** who did it, after the customer. The list shows what the job brought in (+$280), so it adds up to "Came in"; the wages are above it.
- **The registration desk with Car Care:** its line, "Cars, trucks and big rigs.", and a smaller card for each kind on phones, two by two or
  under each other. Four of the big ones ran off every phone. With three kinds, and on a computer, it's as it was. The small ones leave out
  "You can change this later, for free." and "Not now" (the X is the way out).
- **Their faces** are drawn live from the townspeople's own figures (`Phone/FaceView`), so there's no picture to upload. **To look at first in
  Studio:** whether all three show with their real colours. Until a figure is there, the round shows their first letter.

**What the server has to send (Gameplay).** `COMPANY_HIRING.md` section 10, with what the pages need on top in **bold**:

| | |
|---|---|
| The view | `team = { level, second, places, free, price, share, people = { { id, name, look, here, stops, earned } } }`. **`level`** and **`second`**: 18 and 20; **`share`**: the percent they keep (25); **`look`**: the name of their body in `Config/Pedestrians`; `earned`: the company's part. All the people, in the board's order |
| A contract whose visit has begun | `team = { { id, name, look, job, npcId, kept, xp } }`: **`job`** is the job's name as a player reads it, **`npcId`** who it's for, `kept` the company's part, **`xp`** what the player gets for it. Nothing before it's begun |
| The way there | `places.board = { name, at, radius }` |
| The desk | `("Desk", view, { desk = "Jobs", … })`; below 18 with `says = "Opens at Level 18"`, as the others |
| **Two events** | `("TeamBegan", view, { team })` when a visit starts for the first time, and `("TeamDone", view, { team })` with its last stop. `team` as in the contract. Not when a visit is carried on |
| The books' lines | **`by`**: the employee's name |
| The steps | `Hire { person, price }`, with 0 for a place that's paid for; `LetGo { person }`. On a "no" the pages show `message` as it is |

`JobReward.xp` stays the player's own stop's, as written above. Until the server has its part, `tests/companyteam.luau` stands in for it, by
`COMPANY_HIRING.md`'s rules, and the tests play the pages on that. Once `CompanyService` sends `team` itself, that file goes.

**Checked** (2027-01-02): every page on five phone sizes and a computer, drawn from the game's own files; for every job a company can do, the
longer line of the two fits the narrowest screen. Sheet 9 is drawn again from the working pages.

## Left to do

- Standard's own icon: Julie's yes to the copy, the upload, its id.
- Gameplay's server, then the pages against it.
- Hiring: Gameplay's server, then the pages against it, and the live faces looked at in Studio.
- `Phone/PropertyView`, bigger phone held sideways: a long property's name comes close to its price (15 points left).
- To look at in Studio: the last stop's reward on the smallest phone, with a long company name on its own line and a job name on two. By the
  sums it reaches about 15 points into the top bar (about 9 today, at a whole property's last stop), in the middle, clear of Roblox's buttons.
- In Studio at all sizes, then on a real phone, before it opens. In Studio, home buying's Turn 1 comes first.
