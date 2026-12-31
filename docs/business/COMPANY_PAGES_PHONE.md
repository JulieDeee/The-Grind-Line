# The company's pages on the phone: how they were drawn, and what's left to build

Department 12, 2026-12-31. Drawings only: Julie hasn't seen or approved them yet, and nothing in the game uses them.
The words and the examples are Department 05's (`COMPANY_PAGES.md`); the server's steps are in `COMPANY_STEP_1.md`.

**Pictures** (not in git): `captures/business-pages-phone-2026-12-31/`, nine sheets. Each is drawn on the phone as it
usually is, the bigger phone held sideways, held upright, and on a computer. Measured there and on the two smallest phones
(568×262 and 320×510): nothing is cut off, apart from the notes at the end.

## What was there already, and is used as it is

| Page | From |
|---|---|
| Mr. Langford's call | `Phone/CallPage`, as for his first property |
| The contract at the desk | `Phone/PropertyView`'s desk card |
| A contract and its visits in the app | `Phone/PropertyView`'s cards |
| On the way, a stop done | The job card, with the company's name in front of "STOP 2 OF 3" |
| The license | The course certificate's paper (`Util/CertificateLayout`), with the medal where the seal is |

## New: `src/client/Phone/BusinessView.luau`

- **At the desks:** `desk` draws `kinds`, `name`, `pay` and, later, `hire`. Registering and the unit are one card, `pay`.
  "Are you sure?" is asked in the card's own row of buttons, so there's no second window.
- **The Business app:** `draw` draws `start`, `company`, `contracts`, `sign`, `books`, `customers`, `rename` and, later, `team`.
- **The license:** `license`. **The bronze sign:** `sign`, the same on every page and over the unit's door.
- Three tabs: Company, Contracts, Books. Team is the fourth, from Level 18. The customers open from Company.
- No price, level, name or word is written in it: everything comes in the model.

## Words shortened or added while drawing

- "$2,035 in all, before tips. You're paid at every stop." is now "You're paid at every stop, and tips are extra.", and the
  total stands in the list: "3 visits, 8 stops · $2,035".
- "You're ready" is now the green button "Choose" on each kind.
- "Type or pick a name" and "Pick another name", on the amber button, so it's never just gray.
- "Everybody you work for gets a card here." while there are no customers yet.
- "Grounds Care. No rent and no bills." on the paying card; "Your company" on the empty sign; "Or pick one" over the names.
- On the license: "Business License", "Westbridge", "Registered", "Owner".
- "Somebody to work with you", the hiring card's title (Level 18). "Finished once", under a finished contract.
- "You're open for business!" stands over the license when held upright and on a computer. Held sideways there's no room, and
  the medal's own notice says it.
- The smallest phone, held sideways: the kinds leave out their sentence, the note and "Not now" (the X is the way out), the
  names leave out "Or pick one", and the contract says "Three other jobs between visits. No deadline, and ending it is free."

## For building, once it's approved

- `Config/Apps` gets a twelfth app, which makes two full rows of four.
- **The app's picture:** 23 icon packs already have a Business picture. The Standard set has none; it needs
  `Standard_Business.png`, 512×512. The pictures use a stand-in.
- `Phone/CallPage`: "Show me the way" needs two lines under the green button.
- The Wallet: the company's name under a job's payment, and a picture for the company's own payments.
- `HudController`: the company's name on the job card (one line; Gameplay reviews it).
- **A typed name is checked once,** when the player finishes typing (Enter, or a tap outside the box). The button says
  "Checking the name…"; only then does the sign show the name and the button say "Use this name". Not drawn.
- Mr. Langford's call on the two smallest phones: the longer sentence needs a little more room.
- `Phone/PropertyView`, bigger phone held sideways: a long property's name comes close to its price (15 points left).
- Before it opens: in Studio at all sizes, and on a real phone.
