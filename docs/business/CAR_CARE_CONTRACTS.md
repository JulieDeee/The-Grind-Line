# Car Care, opening at Level 18: its contracts and names

Department 05, 2026-12-31. **On paper only.** It fills in what `COMPANY_STEP_1.md` section 8 leaves open for Car Care: contracts and ready names, in the same form as the other three kinds.

**Julie has decided:** Car Care opens at 18 (`docs/world/APPROVALS_2026-12-31.md`, item 13), and car care and events stay separate. **No event is in any of these contracts.**
**The new words are approved too** (`APPROVALS_2027-01-01.md`, item 18): `WORDS_FOR_JULIE_LEVEL_18.md`, section C.

## 1. The contracts

Every stop is a job that customer already calls about, at its own pay and XP. Each contract is the same visit three times.

| Contract (id) | Signs | A visit | Pay a visit | In all | Can be signed at |
|---|---|---|---|---|---|
| **The Auto Spa's rounds** (`AutoSpaRounds`), first at 18 | Mr. Delgado | Fleet Wash Route: Six Stops $375 · Auto Spa Contract, six cars $470 | $845 | $2,535 | 18 only |
| **The Auto Spa's rounds** (`AutoSpaBigRounds`), first from 19 | Mr. Delgado | Fleet Wash Route: Six Stops $375 · Auto Spa Contract, seven cars $565 | $940 | $2,820 | 19 and 20 |
| **The Travel Center's trucks** (`TravelCenterTrucks`) | Mr. Dawson | Forecourt Wash and Truck Parking $315, then Truck Stop Wash: Whole Rigs $470 | $785 | $2,355 | 18 and 19 |
| **The Academy and its cars** (`AcademyCars`) | Mrs. Ingram | Both Floors, Windows, Car Park and Walk $315, then Employees' Cars $315 | $630 | $1,890 | 18 to 20 |
| **Commercial Motors' trucks** (`CommercialMotorsTrucks`) | Mr. Turner | Truck Showroom, Windows, Lot and Apron $280 · Work Truck Detail $345 | $625 | $1,875 | 18 to 20 |

- **Two for Mr. Delgado,** for the same reason as the Community Center's two: at 19 his seven cars replace his six.
- **Only Mr. Delgado has two car jobs of his own.** The other three customers each have one, so their visit is the vehicles and the place they stand in. The other kinds do this too: Property Care's Town Hall contract has
  a lawn in it.
- **All four customers** already call, and are approved with their pictures.

**The order inside a visit,** preferred as always, never a must:
- **Travel Center:** the forecourt and the truck parking first, then the rigs. The litter job can't be done round parked rigs.
- **Academy:** the building and the car park first, then the cars. No litter is picked up while the instructors' cars stand there, and they stay 20 seconds after the wash.

**In the lists** (26 letters at the most): "Fleet wash, six stops" · "Six cars round the city" · "Seven cars round the city" · "Forecourt, truck parking" (there already) · "Three whole rigs" · "Floors, windows, car park" ·
"The instructors' cars" · "Showroom, windows, lot" · "Four work trucks"

## 2. What's live and what isn't

| Live today | Approved and built, but not open |
|---|---|
| Fleet Wash Route: Six Stops, and the cleaning stops at the Travel Center, the Academy and Commercial Motors | Auto Spa Contract (six and seven cars), Truck Stop Wash: Whole Rigs, Employees' Cars, Work Truck Detail |

**So every one of these contracts waits for a job that isn't open yet.** Julie approved those jobs with the job list on 2026-12-28 (item 2). They haven't been in Studio or timed. Nothing has to be switched on for the
contracts: each one is offered by itself as soon as its jobs can ring (`Companies.ready`).

**If the car jobs aren't open when Level 18 is,** Car Care shouldn't show at all yet. See section 5.

## 3. Does it pay?

What an owner makes an hour over players today, by `tools/economy/contracts`, 95 and 60 seconds between jobs:

| Contract | 18 | 19 | 20 |
|---|---|---|---|
| The Auto Spa's rounds | +9%, +6% | **+11%, +7%** | **+12%, +8%** |
| The Travel Center's trucks | +9%, +6% | +9%, +6% | |
| The Academy and its cars | +6%, +4% | +6%, +4% | +6%, +4% |
| Commercial Motors' trucks | +5%, +3% | +5%, +3% | +5%, +3% |

- **All but one are inside what Julie was told,** 1% to 9% more. The Auto Spa's bigger rounds, at 19 and 20, come to 11% and 12% for a player with 95 seconds between jobs; 7% and 8% at 60 seconds. The visit's pay didn't
  change. Ordinary calls at 19 and 20 now bring a little less, since Level 16's new pay and Restaurant Row's smaller jobs.
- **My recommendation: leave it for now.** Both figures rest on a car job that hasn't been timed. If it's still over 9% once it has been, the contract changes before Level 18 opens.
- **Tried and left out: Ms. Jensen's tow trucks** with her body shop ($500 a visit). An owner would make only 1% to 3% more than players today, so it's hardly worth signing. It stays an ordinary call, and one of the jobs an
  employee can do.
- **These times are estimates** for the five new car jobs. The table is run again when Gameplay has timed them, before Level 18 opens.
- **With an employee:** $520 to $740 more an hour each (`COMPANY_HIRING.md` section 4).

## 4. One small exception, which Gameplay says yes to

Today a contract can only be signed while every stop still rings for the player: their level and the five below. At 20 the Academy's and Commercial Motors' cleaning jobs (Level 14) have just stopped. **With the rule as
it is, Mr. Delgado would be the only Car Care customer at 20,** although two contracts can be open from 19.

**I'd allow one level more when another stop of the same visit still rings.** That's the "18 to 20" of those two, and the Travel Center's 19. The sums above include it. Nobody is called about an old job; it's only a stop
in a contract they chose. Nothing in the game stops it: only a test checks the levels, and Gameplay changes that.

## 5. For Gameplay

- **`hasContracts("CarCare")` becomes true as soon as these are in the list,** also while none of their jobs is open. Then the desk would show Car Care with a first contract nobody can sign, and a player could register
  for it. **Instead (Gameplay):** a kind is shown, and can be registered or changed to, when **any** of its contracts
  that could be signed at that level is `ready`. "First contract" then names the one the player would really get. Below 18 the same is asked for Level 18, so the desk doesn't promise Car Care while its jobs are closed.
  Like `Needs` in `COMPANY_HIRING.md`, this belongs in before Level 17 opens.
- **Ten car care jobs first,** as for every kind. Every car wash and detail since Level 2 counts.
- **The cars that come with a job need work first.** A call checks there's room for them and holds their places; a contract's stop only asks whether the place is free. Gameplay builds that with Car Care's contracts. Then a
  stop without room for its cars isn't free, and the visit says so as for any stop somebody is at.
- **Mr. Langford calls about Employees' Cars too.** While the Academy's contract is open, nobody calls about that job, as the server does already for every job under contract.

**The lines for `Config/Companies`:**

```lua
{ id = "AutoSpaRounds", kind = "CarCare", npcId = "Delgado", visits = visit("FleetWashRouteSix", "AutoSpaContractSix"),
	levels = { 18, 18 }, first = { 18, 18 } },
{ id = "AutoSpaBigRounds", kind = "CarCare", npcId = "Delgado", visits = visit("FleetWashRouteSix", "AutoSpaContractSeven"),
	levels = { 19, 20 }, first = { 19, math.huge } },
{ id = "TravelCenterTrucks", kind = "CarCare", npcId = "Dawson", visits = visit("TravelCenterGrounds", "TruckStopWashWhole"),
	levels = { 18, 19 }, before = { TruckStopWashWhole = "TravelCenterGrounds" } },
{ id = "AcademyCars", kind = "CarCare", npcId = "Ingram", visits = visit("AcademyCare", "EmployeesCars"),
	levels = { 18, 20 }, before = { EmployeesCars = "AcademyCare" } },
{ id = "CommercialMotorsTrucks", kind = "CarCare", npcId = "Turner", visits = visit("CommercialMotorsCare", "WorkTruckDetail"),
	levels = { 18, 20 } },
```

Their `name` and `line` are in `WORDS_FOR_JULIE_LEVEL_18.md`, section C, approved by Julie on 2027-01-01.

## 6. The ready names

Six, 20 letters at the most: **Two Bucket Car Care** · **Clear Coat Car Care** · **Good Sponge Car Care** · **Clean Wheel Car Care** · **First Rinse Car Care** · **Bright Bumper Care**
