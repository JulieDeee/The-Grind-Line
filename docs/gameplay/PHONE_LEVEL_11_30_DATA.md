# Phone data for Levels 11–30 (Department 12, P12.2)

**State:** Julie approved the approach on 2026-12-18 (P12.2 section 7, "Level 11–30 support in the
nine apps"). The shapes below are **proposals** for each owning department to review. Nothing here
is in the game yet.

**Dates (2026-12-19):** milestones are now reached when the work is done, not by date (Julie,
through Executive Development). The "needed by" dates below are the order and a target pace, not
deadlines. Each answer comes to Department 12 when its department finishes it.

## The rules (Julie, 2026-12-18)

- **Every field below is optional.** When it's missing, the phone does exactly what it does today,
  so Levels 1–10 don't change.
- **The phone never edits these files.** Each department adds its own entries, in its own file,
  when its content is approved. Department 12 changes only the phone's own files: the app modules
  in `src/client/Controllers`, `Util/Garage`, `Config/Apps` and the new phone helpers.
- **No placeholder content in the game.** Sample entries live only in the tests
  (`tests/fixtures/phone_levels_11_30.luau`), never in `src`.
- **No new mechanics, prices, purchases, unlocks or saved fields.** Buying a home, a vehicle
  dealership, business assets and the Commercial equipment tier each need their own approval.
- **Ready for Level 60.** No phone file holds a level number or a district name. Maplewood's five
  Maps places moved into `Config/Districts` on 2026-12-19 (D1), so there is no exception left. The
  tests run each app with levels up to 60, three or more districts, and district unlock levels
  up to 60.
- **Renaming a field is fine.** If an owner prefers other names, tell Department 12 (through
  Executive Development) before January 3. It's a small change on the phone's side.

## What the phone already reads (no request)

| Content | From | Fields used | Owner |
|---|---|---|---|
| A customer's district | `Config/NPCs` | `district` (nil: Maplewood) | Gameplay Development |
| District unlock levels | `Config/Districts` | `name`, `kind`, `unlockLevel` | World Development |
| Vehicles | `Config/Vehicles` | `kind`, `mount`, `class`, `KIND_NAME` | Department 03 |
| Equipment tiers | `Config/Items` | `TIERS` in order, `active` | Gameplay Development |
| Levels | `Config/Levels`, `Config/Apps` | the level number; `unlockLevel` | Gameplay Development |
| Skill levels | `Util/SkillLevels` | `#THRESHOLDS` (the top skill level) | Gameplay Development |
| Qualification tiers | `Config/Qualifications` | `TIERS` (Foundation, Advanced) | Gameplay Development |

Garage words its buttons by `mount`: "Carried" (a bicycle) keeps today's words (Ride, Dismount,
Store), and "Seated" (a car or truck) gives Drive and Get out. A vehicle without `mount` counts as
"Seated". Garage groups vehicles by `class` (Personal, Commercial).

**Confirmed by Department 03 (2026-12-18):**
- `kind` and `class` are the fields, and `KIND_NAME` names each kind. Every new vehicle sets
  both, and `Config/Vehicles`' own validation checks it.
- **Garage lists only the vehicles the player owns,** from `Vehicles.LIST`, as it does today. It
  never lists `Vehicles.DRIVEN`.
  - DRIVEN's Work pickup is a test drive for the listed testers only. Nobody owns or buys it.
  - Its prices, levels and buying aren't approved, and no other vehicle can be driven until
    Julie approves the next phase.

## Outstanding dependencies: the proposed shapes

### D1. Districts: World Development (for L1 Maps). DELIVERED 2026-12-19

**Delivered as proposed** in commit 7165d87, and in Studio:
- `order`, `area` and `places` for Maplewood (order 1) and Westbridge (order 2).
- Maplewood keeps its five places word for word.
- Westbridge has four places, shown from Level 11: Westbridge Commons, Commerce Park, Motor Row
  and the Transportation & Logistics Academy. Julie approved them on 2026-12-19.
- Cedarbrook (renamed from Brookhaven on 2026-12-19) has no entry, and stays hidden until it's
  built. Its Maps entries use the name Cedarbrook.
- World Development's note: `area` is the ground a player can stand on, for the status bar. Lawns
  keep their own grass zones.

`Config/Districts`, added to each district's entry:

```lua
export type MapPlace = {
	name: string, -- "Commerce Park"
	detail: string, -- one short line: "Warehouses and loading docks"
	level: number?, -- shown from this player level on (default: the district's unlockLevel)
}

-- added to District:
	order: number?, -- where it comes in Maps (default: by unlockLevel, then name)
	area: { minX: number, maxX: number, minZ: number, maxZ: number }?, -- the ground it covers
	places: { MapPlace }?, -- Maps' list for this district, in order
```

- **With them:**
  - Maps lists every district the player has reached, each with its places.
  - The status bar and the Grind Line empty screen name the district the player is standing in.
- **Without them:**
  - Maplewood shows today's five places.
  - A district without `places` isn't listed.
  - The status bar says the first district, Maplewood, as today.
- `area` uses the same bounds shape as `Config/Lifestyle` homes. The district readiness step 4
  ("grass by area", DISTRICT_ARCHITECTURE.md) needs each district's area too, so one field can
  serve both.

### D2. The call: Gameplay Development (for L2 Grind Line). REVISED 2026-12-19

**Superseded (2026-12-19):** this section's earlier proposal (the `travel` and `newCustomer` fields
and the 1,400 and 1,800 XP figures). The current rules are in MASTER_DEVELOPMENT_ROADMAP.md section
0, which wins wherever anything here disagrees.

**Julie's directive (2026-12-19, evening):** the travel allowance and the new-customer bonus are
removed completely. Jobs pay a fixed payment, plus the quality tips, which stay. So the call card
adds no money lines, and `CallInfo` needs no `travel` or `newCustomer` field. The phone never
showed either one: they were only in this proposal.

What the phone shows for Levels 11–30:
- **The call card:** pay, XP, time and gear, as today.
  - The district comes from the caller's `Config/NPCs` `district`.
  - Westbridge customers' calls look like Maplewood's. Level 11 is Maplewood's jobs at a larger
    scale; Level 12 brings the commercial jobs.
- **Rolling job eligibility:** customers call for jobs from the player's level and the five levels
  below it. The server already decides which calls ring, so the phone only describes the rule,
  for example "Customers call you for jobs from Level 6 to Level 11".
  - **Delivered by Gameplay Development (2026-12-19).** It's on branch `gameplay/reconcile`
    (9354d5a) and reaches Studio and main at Gameplay's next Studio turn.
    - `Calls.LEVELS_BELOW = 5`.
    - `Calls.WINDOW`: true only where the new progression runs. It equals `Levels.V6`, so it's
      true in Studio only until Julie approves version 6's publication.
  - **The phone describes the span only while `Calls.WINDOW` is true.** Published servers keep
    Maplewood's calls unchanged, so the phone says nothing new there.
  - The span is accurate: an offer's level is the higher of its job's and its customer's.
- **Level 12** holds nine commercial jobs. Four customers (Mrs. Chen, Ms. Vasquez, Ms. Parker and
  Ms. Moretti) call from Level 12 and are introduced then.
- **Gameplay's checks (2026-12-19):**
  - No travel or bonus wording is left in the call, the payment lines, the reward card,
    `Config/MessageTexts` or `Config/NPCs`, and a test checks it.
  - No player-facing "Bank" is left in Gameplay's texts.
  - Mrs. Becker's place and lines say Harvest Foods. The Directions target id stays
    "KeystoneFoods", so D5 needs nothing.
- **Julie approved (2026-12-19, late):** Gameplay's 17-job Level 11 and 12 list (Town Hall
  documents at Level 11), the revised introductions, and the six-level window, Maplewood included.
  The phone's side of her conditions:
  - **Previously met customers stay in Contacts.** The Customers tab lists every customer the
    server's Contacts record holds, with no level filter, so nobody drops out when the window
    moves. Relationships, stars, skills and job history are the server's records; the phone only
    shows them.
  - **Preferred work is kept.** The phone lists every skill and never clears the saved choice.
  - **No assignment is interrupted, and the fallback when the window has too few jobs:** both are
    Gameplay's server rules.
  - **The fallback (Gameplay, 2026-12-19; branch `gameplay/reconcile`, bd76599):** it can bring back
    work from below the window, never above the player's level and never work they haven't
    unlocked. It comes on when fewer than 3 different jobs are free in the window, or when the
    player's course or Preferred Work skill has nothing in the window (Animal Care from Level 10).
    - The flag: `fallback = true` on `Calls.CallState` (sent with `CallUpdate`) while the last
      offers were widened, nil otherwise.
    - **The phone describes the span only when `Calls.WINDOW` is true and `fallback` is nil.**
      Otherwise it says nothing about the span.
- **Later (backlog, no work now):** asking a previously met customer for work, from Contacts.
- **Coming later: many places per customer.** Level 11 may grow from 8 assignments to about 60–85
  across Westbridge's properties, with the same mechanics.
  - The call card must show the offer's own place, not one place per customer. Today it shows the
    caller's `NPCs` `place`, one string.
  - Contacts should show the customer's own place and, at most, a count of the places worked.
  - **Agreed with Gameplay (2026-12-19):** optional `place: string?` and `district: string?` on
    `Calls.CallInfo` (the ringing, active and recent calls; offers never reach the phone). For
    example, "Westbridge Travel Center: diesel lanes". They're set only when the work area isn't
    the customer's own place; otherwise nil, and the card shows the customer's place as today.
    Contacts keep `NPCs.place`. Gameplay adds them with the Level 11 expansion and tells
    Department 12 when they're in.
- **Customer introductions:** already in `Config/Messages` (the `NewCustomer` kind, "Introduction").
  They stay, with no bonus.
- **Levels and XP:** the phone reads `Config/Levels` (`MAX_LEVEL`, `XP_TO_NEXT`). The 3,000 XP from
  Level 11 to 12 shows with no phone change.

### D3. Credentials: Gameplay Development and Department 03 (for L5 Skills)

**Replaced on 2026-12-26 (Level 14).** The forklift credential comes from a taught course, not from
`Config/Qualifications`. The course is in `Config/Training`, the server sends how it stands
(`TrainingUpdate`, `Util/TrainingRules.view`), and Skills shows it on the Career tab
(`SkillsView.credentials`): held with the day it was earned, or how far the player is and where it's
taught. The rest of this section is the 2026-12-18 proposal, kept for the record. Class B and Class A
have no course yet.

Department 03 accepted the shape on 2026-12-18. Gameplay Development, which owns the file, still
has to confirm it. L5 no longer waits on December 22, because it ships with no entries (below).

`Config/Qualifications`, a third kind beside Course and Certification:

```lua
export type Credential = {
	id: string, -- "ForkliftOperator", "ClassB", "ClassA"
	kind: "Credential",
	name: string, -- "Certified Forklift Operator", "Class B", "Class A"
	tier: string, -- a Qualifications.TIERS id: "Advanced"
	center: string, -- where it's trained: "WestbridgeTransportAcademy"
	vehicle: string?, -- what it's for, as shown: "Forklift", "Box truck", "Day cab with a 28-ft pup"
	requires: { string }?, -- qualification ids needed first (the course design, for Julie's approval)
}
```

- **With them:** Skills lists each credential under its tier, as held or not held.
- **Without them:** Skills is as today, and the Advanced tier stays hidden while it's empty.
- **Held:** the phone reads it from the player's saved `Certified[id]`, like a certification, so
  no new saved field is needed. If Gameplay Development saves credentials elsewhere, the phone
  follows.
- The academy keeps the three as separate qualifications, and none grants another (approved,
  TRANSPORT_ACADEMY_PLAN.md section 6).

**Department 03 accepted the shape on 2026-12-18, with these conditions:**
- `vehicle` stays display text. The forklift isn't a `Config/Vehicles` entry, and Class A's
  vehicle is a tractor with a trailer.
- The ids (ForkliftOperator, ClassB, ClassA) and the names are the academy plan's approved ones,
  and stay as they are.
- `requires` stays nil. Whether Class B comes before Class A is for the course design, which needs
  Julie's approval.
- **Recognition only.** A credential never unlocks or blocks driving. Julie's M0/M1 approval has
  no commercial qualifications or career restrictions, so the Skills app shows a credential and
  nothing more.
- **There are no entries yet, on purpose.** Three credentials nobody can earn would be
  placeholder content.
  - The entries come with the academy's courses, in Gameplay Development's file, or sooner if
    Julie asks.
  - L5 ships without them, and the Advanced tier stays hidden while it's empty.

### D4. Homes: Residential Development, needed by December 25 (for L6 Home)

`Config/Lifestyle`, added to each `HOMES` entry:

```lua
-- added to Home:
	homeType: ("Studio" | "Apartment" | "Townhouse" | "House")?, -- shown on the home's card
	district: string?, -- a Config/Districts name (default: Maplewood)
```

- **With them:** the Home app shows each of the player's homes with its own type and district.
- **Without them:** the studio shows "Studio", as today.
- **Out of scope:** listing homes for sale, and buying or moving, are Residential Development's
  feature with its own approval. Until then "More homes" keeps today's text.

### Future home and vehicle unlocks (Julie, 2026-12-19)

The phone shows what's coming the way the home screen already shows a locked app with its
unlock level.
- **A home or vehicle with an approved level** in its department's config (`Config/Lifestyle`,
  `Config/Vehicles` and `Config/Items`) shows as a locked card with a word and an icon, for example
  "🔒 Level 14", in the Home app or the Garage. It never shows a price or a Buy button until its
  price and buying are approved.
- **Without an approved level**, nothing shows. That's how it is today, because no Westbridge
  home and no vehicle beyond the Cruiser Bicycle has one yet.
- **Not a phone decision:** which homes and vehicles unlock, and at what level. Those stay with
  Residential Development and Department 03.

### D5. Messages: Gameplay Development (World Development for the shops), needed by December 26 (for L8)

`Config/Messages`:

```lua
-- added to Sender:
	path: { string }?, -- the shop's instance from Workspace, for Directions (default: MainStreet[place])

-- added to BUTTON_APPS:
	Bank = true, -- a message button may open the Wallet
	Home = true, -- and the Home app
```

- **With them:**
  - Directions work for shops outside Maplewood's Main Street.
  - Message buttons can open the Wallet and Home.
- **Without them:**
  - Directions are as today.
  - A Wallet or Home button is refused, as today.
- The phone's own Messages text ("Maplewood's residents…") follows the districts the player has
  reached. That's a phone change.
- The message texts themselves (`Config/MessageTexts`) stay with Gameplay Development.

## Readiness: the phone and the content are separate

The **phone** is ready when the app shows any entry its department adds. The **content** is ready
when that entry exists in the game. Only the phone column is Department 12's.

| Area | Phone ready (Department 12) | Content in the game | Content owner | Session open? |
|---|---|---|---|---|
| L1 Maps and status bar | Dec 30 | Partly: Westbridge's entry and its four approved places are in `Config/Districts` (D1, 7165d87). Westbridge itself is built only in Grind Line Test, and Cedarbrook (once Brookhaven) is hidden until it's built | World Development | Yes |
| L2 Grind Line call card | Dec 30 | No: no Level 11 or 12 jobs in `Config/Jobs`, and `Levels.MAX_LEVEL` is 10. Gameplay's level cap (3,000 XP from Level 11 to 12) is on its branch. No travel allowance or new-customer bonus (removed 2026-12-19) | Gameplay Development | Yes |
| L3 Contacts | Dec 30 | No: no Westbridge customers in `Config/NPCs`; new names and portraits need Julie's approval | Gameplay Development; Business Development | No |
| L4 Garage | Dec 22 | Partly: only the Cruiser Bicycle can be owned. Commercial Motors' models are approved; prices, levels and buying are not. Fields confirmed by Department 03 on 2026-12-18 | Department 03 | Yes |
| L5 Skills | Dec 24 | No, by design: the credentials come with the academy's courses, whose design waits for Julie's approval (Department 03, 2026-12-18) | Gameplay Development; Department 03 | Department 03 only |
| L6 Home | Dec 26 | No: one home (the studio). Westbridge homes are proposed | Residential Development | No |
| L7 Inventory | Dec 31 | No: the Commercial tier needs Julie's approval | Gameplay Development | No |
| L8 Messages | Dec 27 | No: no Westbridge senders or Level 11 introduction texts in config | Gameplay Development; World Development | No |
| Community | Already | Nothing new is planned for the playtest | Gameplay Development | No |

**At the January 8 playtest:** if no content arrives, all nine apps still work as they do today
for Levels 1–10, and they're ready for Levels 11–30. Westbridge places, jobs, customers, homes and
credentials appear only once their departments add them.
