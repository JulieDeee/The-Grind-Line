# A company: what's saved, the server's steps, and the later contracts (Department 05, 2026-12-31)

**Status: reviewed and built on disk by Gameplay the same day, switched off (`Levels.COMPANIES`), not in Studio.** The design is sound and built as written, but for the changes in section 8. Julie approved
the plan behind it (`LEVEL_17_BUSINESS_PLAN.md`, section 13). What the pages say is in `COMPANY_PAGES.md`.

It follows what works already: buying a home (`Data/HomeSave`, `HomeBuyingService`) for everything that's paid for, and whole properties (`Util/PropertyRules`, `PropertyService`) for the visits.

## 1. What Gameplay is asked to confirm

| # | Question | What I'd expect |
|---|---|---|
| 1 | No new save version? | Yes: `Companies` is a new part of its own, so older saves get it by themselves, as `Properties` and `Homes` did |
| 2 | **How does an ordinary job become a contract's stop?** The biggest piece of work here (section 5) | A mark on the call, in place of `stopOf` on the job |
| 3 | Can the count of three be taken down inside `JobService.complete`'s own save update? | Yes, where a property's stop is marked done today |
| 4 | Which jobs belong to which kind (section 2)? | The job's biggest skill, Customer Service left out, and event setups to no kind |
| 5 | May a contract that's been signed be finished after its jobs have left the six-level window? | Yes. Signing checks the window; working doesn't |
| 6 | The later contracts (section 6) | As listed |

## 2. What's saved

```lua
Companies = {
	Open = "",                       -- the company the phone shows ("" = none). Always "1" until Cedarbrook
	Invite = { Rings = 0, At = 0, Answer = "" },   -- Mr. Langford's call: "", "NotNow" or "Show"
	List = {
		["1"] = {
			Kind = "Grounds",                -- "Grounds", "Cleaning" or "Property"
			Name = "Long Lawn Company",      -- what the player typed; "" when a ready name is used
			Ready = "",                      -- a ready name's id
			At = 0, Level = 17,              -- registered: when, and the player's level then
			Paid = 2000, Currency = "Cash",  -- what registering cost
			Unit = nil,                      -- { Id = "Unit3", At, Price, Currency }
			Wait = 0,                        -- other finished jobs until the next visit; 0 = ready
			Contracts = {                    -- open ones, by contract id. One at the most at 17 and 18, two from 19
				FernwayProperties = {
					At = 0,                  -- signed
					Visit = 1,               -- the one that's next or being done, 1 to 3
					Started = false,         -- this visit has begun
					Done = {},               -- this visit's finished stops, by job id
				},
			},
			Finished = {},                   -- contract id -> how many times it was finished
			Served = {},                     -- customer id -> jobs the company has done for them (the wall)
			Books = {
				Jobs = 0, Visits = 0,        -- all time
				In = 0, Wages = 0,           -- all time. Kept = In - Wages, never saved
				Week = { Id = "2026_53", Jobs = 0, In = 0, Wages = 0 },
				Lines = {},                  -- the last 20, newest first: { At, Job, From, In, Wages }
			},
			Team = {},                       -- from Level 18: COMPANY_HIRING.md section 10
			Needs = nil,                     -- only a later version writes it (hiring: 2). Section 8, 8
		},
	},
}
```

| Rule | Why |
|---|---|
| **A company has an id, and there's a list from the first day** | A second one in Cedarbrook changes nothing that's saved |
| **Contracts are a list too** | Two can be open from Level 19, without moving the first one |
| **`Wait` belongs to the company, not to the contract** | Ending one contract and signing another can't skip the wait |
| **Everything's saved by name, never by number** (stops, contracts, customers, units) | A changed list can't mark the wrong one done |
| **The full price is saved with each purchase** | Anything decided later about giving money back can use it |
| **The books only record. They never pay** | The job pays, as it does today. If the books were ever wrong, no money would be |
| **The books count each job's pay, without tips** | A contract's total does too, and wages are 25% of the pay (Julie, 2027-01-01; the company keeps 75%). The Wallet lists tips on a line of their own already |
| **"Kept" is worked out, not saved** | Two numbers can't disagree |
| **Nothing goes on the player's attributes** | They're full, and other players could read them |

**Which jobs count for which kind.** The job's biggest skill in `Config/Jobs`, Customer Service left out: Landscaping is Grounds Care, Cleaning is Cleaning, Property Maintenance is Property Care.
**Event setups count for no kind,** though their biggest skill is Property Maintenance: a wedding isn't painting or washing. A contract's stop always counts for its own company, whatever its skill.

**When the save opens,** as `PropertyRules.of` does:
- anything missing or of the wrong type is put right;
- a stop that's no longer in the contract's visit is dropped. If that leaves the visit empty, the visit is done;
- **a kind, contract or unit this server doesn't know is left exactly as it is,** and the phone is told (`unknown`, section 4). An older server never empties a newer company;
- `Books.Lines` is cut to 20, and a new week starts `Week` again.

**The size:** about 2,000 characters for a company that has served every customer in the game.

## 3. Two things every step keeps to

**The order.** A save update doesn't undo itself, so:
1. anything that waits (Roblox's text filter) happens **before** the save update;
2. inside the update, **every check first,** in the order of section 4's tables;
3. then only changes that can't fail: the cash, the company, the Wallet's line.

**What the phone sends:** ids, and the price it showed. The server works out every price, level, count and offer again. Every answer is `{ ok, reason?, message? }`, and the page can show `message` as it is.

**The Wallet's lines** aren't earnings and don't touch lifetime earnings: "Company: registration" (−$2,000) and "Company: the unit" (−$3,000). A job done for the company keeps its usual line, with the
company's name after it.

**One switch opens it all,** `Levels.COMPANIES`, off. While it's off, `GetCompany` answers `{ open = false }`, every step is refused with `Closed`, and nothing reads or writes `Companies`. A test
should fail if it's on while the top level is under 17.

## 4. The server's steps, and every refusal

`GetCompany()` gives what the pages need (the end of this section). `CompanyAct(action, request)` does everything that changes something. `CompanyUpdate(why, view, extra)` tells the phone.

**Every step can be refused with these, checked first and in this order:**

| Reason | When | What the player reads |
|---|---|---|
| `Closed` | The switch is off | "Companies aren't open yet" |
| `NotLoaded` | The save isn't loaded | "Your save is still loading" |
| `Busy` | Another step of theirs is still running, or too many taps | "One moment" |
| `Unknown` | A broken request, or an id that doesn't exist | "That didn't work. Please try again" |
| `Company` | The step needs a company and there's none (not for `Answer`, `CheckName` and `Register`) | "Register your company first, at the Enterprise Center" |
| `Newer` | This server doesn't know the company's kind | "Your company is safe. Try again later" |

### `Answer`: Mr. Langford's call

`{ answer = "Heard" }` once the call is on the screen, then `"NotNow"` or `"Show"`. It works like Mr. Lockwood's call (`HOME_BUYING_SERVER.md`, section 6): only a heard call counts, and a missed one
rings once more on another day. After "Not now" he never rings about it again. **It's due** at Level 17, with no company, when a job call would ring, never as the first call after joining, never at
the wheel or on a bike, and after a level-up card. No refusals of its own. After "Show", job calls wait while the player is on the way, as they do on the way to his office.

### `CheckName`: `{ name }`

| Order | Reason | When | What the player reads |
|---|---|---|---|
| 1 | `Short` | Fewer than 3 letters or numbers, spaces at the ends taken off | "A little longer, please: 3 letters at least" |
| 2 | `Long` | More than 20 characters | "20 letters at the most" |
| 3 | `Letters` | Anything but letters, numbers, spaces and & ' - . | "Letters, numbers, spaces and & ' - . only" |
| 4 | `NoFilter` | Roblox's filter can't be reached | "Names can't be checked right now. Pick a ready one, and change it later for free" |
| 5 | `Name` | The filter changed anything in it | "That name can't be used. Try another" |

- **The filter:** `TextService:FilterStringAsync(name, userId)`, then `GetNonChatStringForBroadcastAsync()`, Roblox's way for a sign others can see. It's asked once, when the player sends the name,
  never while they type. A name that comes back changed is refused, never shown with "####".
- **A yes is remembered on the server for this visit,** with the exact text, so `Register` and `Rename` don't ask again.
- **Filtered again each time it's read back from the save,** as Roblox asks for stored text. If it no longer passes, or the filter can't be reached, the sign and the pages show the kind's name ("Grounds
  Care") until it does. The saved name isn't touched.
- **Never shown unfiltered to anybody, its owner included.**
- **Names needn't be different from other players'.** Only the owner and their guests see one.

### `Register`: `{ kind, name? , ready?, price }`

| Order | Reason | When | What the player reads |
|---|---|---|---|
| 1 | `Owned` | They have a company. **A second tap ends here** | "You already have a company" |
| 2 | `Level` | Under 17 | "Opens at Level 17" |
| 3 | `NotHere` | More than 14 from the registration desk | "Come to the registration desk at the Enterprise Center" |
| 4 | `Kind` | The kind isn't open yet (Car Care before 18) | "Opens at Level 18" |
| 5 | `Jobs` | Fewer than 10 finished jobs of that kind (`Stats.ByJob`) | "4 more cleaning jobs first" |
| 6 | the name's own | A typed name that hasn't passed `CheckName`, or an unknown ready name | as above |
| 7 | `Changed` | The price shown isn't the price now | "The price has changed. Please have another look" |
| 8 | `Funds` | Not enough cash | "You need $400 more" |

**Then, together:** the cash goes down $2,000; `List["1"]` is made with `Wait = 0`; `Open = "1"`; the Wallet's line. **Afterwards:** the medal check, `CompanyUpdate("Registered")`, and a metrics line.

### `Unit`: `{ unit, price }`

`HaveUnit` ("You already have a unit"; a second tap ends here), `NotHere` (more than 14 from that unit's door: "Come to the unit's door"), `Changed`, `Funds`.
**Then, together:** the cash, `Unit`, the Wallet's line. **Never refused for being full:** any number of players can have the same one.

### `Sign`: `{ contract }`

| Order | Reason | When | What the player reads |
|---|---|---|---|
| 1 | `Signed` | It's open already. A second tap ends here | "You've signed this one" |
| 2 | `Full` | One is open at 17 and 18, two from 19 | "Finish the contract you have first" |
| 3 | `NotOffered` | It isn't one of the contracts offered now (section 6) | "That contract isn't open right now" |

**Then:** the contract is added at visit 1, and its customer joins the player's contacts if they weren't there. Nothing is paid, and `Wait` stays as it is. It can be done on the phone as well as at the desk.

### `Start`: `{ contract }`, a visit or the rest of one

| Order | Reason | When | What the player reads |
|---|---|---|---|
| 1 | `NoContract` | It isn't open | "Sign a contract first" |
| 2 | `Wait` | The visit hasn't begun and `Wait` is above 0 | "Ready after 2 more jobs" |
| 3 | `OnJob` | They're on a job, or the next stop is about to start | "Finish this job first" |
| 4 | `Property` | A whole property with one of the same stops is waiting on the phone | "Finish Willow Crescent first, or give up the rest" |
| 5 | `Paused` | A run, a course or an event | "That can wait until you're done here" |
| 6 | `Ringing` | A call is ringing | "Answer your call first" |
| 7 | `Taken` | Somebody's at every stop that's left | "Somebody's working at every stop that's left. Try again in a few minutes" |

**Then:** the nearest free stop starts through `CallService.take`, and `Started = true`. If it can't start, nothing is saved.

### `Later`, `Skip` and `End`

| Step | What it does | Refused with |
|---|---|---|
| `Later` | Puts the visit aside until the next stop's work begins. Free, and it stays begun: no new wait | `OnJob` once the work has begun |
| `Skip` `{ contract }` | Drops the rest of this visit. **It counts as used:** the next visit comes, and `Wait = 3`. Finished stops stay paid | `NoContract`; `NotBegun` ("This visit hasn't started"); `OnJob` |
| `End` `{ contract }` | Ends the contract. Finished stops stay paid. If a visit had begun, `Wait = 3`; if not, `Wait` stays | `NoContract`; `OnJob` |

**The phone asks "Are you sure?" before `Skip` and `End`.** Both are free.

### `Rename` and `Kind`

| Step | Refused with |
|---|---|
| `Rename` `{ name? , ready? }` | `Same` ("That's its name already"), then the name's own refusals. Free |
| `Kind` `{ kind }` | `Same`; `Contract` ("Between contracts only: finish or end yours first"); `NotHere` (the registration desk); `Kind`; `Jobs`. Free. The name, unit, books and wall stay |

### `Hire`, from Level 18

Written in full before Level 18's part is built (the plan, section 14, step 9). The place in the save is ready. Known now: $2,500, `Level` ("Opens at Level 18", the second at 20), `Full`, `Changed`, `Funds`.

### What `GetCompany` gives

```lua
{ open = true, level = 17, cash = 24300,
  prices = { register = 2000, unit = 3000 },
  kinds = {                                     -- for the registration desk, in the order to show
    { id = "Grounds", name = "Grounds Care", level = 17, jobs = 10, need = 10, first = "Langford" },
    { id = "Cleaning", name = "Cleaning", level = 17, jobs = 6, need = 10, first = "Collins" } },
  ready = { { id = "LongLawn", name = "Long Lawn Company" } },   -- the chosen kind's
  invite = { answer = "" },
  company = {                                   -- nil before registering
    id = "1", kind = "Grounds", name = "Long Lawn Company",      -- already filtered
    unknown = false,                            -- true: "Your company is safe. Try again later", and nothing else
    unit = { id = "Unit3", name = "Unit 3" },   -- nil without one
    wait = 2,                                   -- "Ready after 2 more jobs"
    contracts = { { id, name, npcId, visit = 2, of = 3, begun = false,
        stops = { { jobId, name, pay, xp, done } }, pay = 785, left = 785 } },
    offers = { { id, name, npcId, line, visits = { { stops, pay } }, pay = 2035 } },   -- one or two
    books = { week = { jobs, came, wages, kept }, all = { jobs, visits, came, wages, kept },
        lines = { { at, name, npcId, came, wages } } },
    wall = { { npcId, jobs } } } }              -- the customers served, most jobs first
```

- **A stop has the same shape as a whole property's,** so the phone can use the pages it has: the call card, "Stop 2 of 3", the reward, "Carry on".
- **On the job card,** `info.stop` as today, with `company = "Long Lawn Company"` beside it.

## 5. How a visit runs

1. **It never rings.** The player starts it. The next stop then follows by itself about 5 seconds after the reward, as at a whole property.
2. **Each stop is the ordinary job it is:** its pay, tip, stars, XP, skills, tools and quality. Nothing is added.
3. **When a stop is finished,** in the same save update that pays it: the stop is marked done; the books, the customer and the wall go up. On the visit's last stop, `Visit` goes up by one and
   `Wait = 3`. On the last visit, the contract leaves `Contracts` and `Finished` goes up.
4. **When any other job is finished,** in its own update: if `Wait` is above 0 it goes down by one. A whole property counts once, on its last stop. A visit's own stops never count.
   If the job is of the company's kind, it also goes into the books and onto the wall.
5. **A stop under contract doesn't ring as a call** for this player, and Mr. Langford's properties don't either while `FernwayProperties` is open. Everybody else still gets them.
6. **Two owners at one place:** only the stop being worked is held, as today.
7. **Leaving the game** mid-stop: the stop starts from its beginning next time; finished ones stay done.

**The part that needs the most work.** Today "carry on later", the free way to a stop, putting a stop aside, and marking it done together with its pay all look at `Jobs[jobId].stopOf`, in about ten
places in `JobService` and two in `CallService`. Every contract but Fernway's uses ordinary jobs, which ring on other days and have no `stopOf`. Setting `stopOf` on them would stop them ringing for everybody.
So I'd ask the **call** whether it's a stop ("this call is stop 2 of a visit"), and let whole properties answer the same question from the job. Gameplay decides how.

**What an older server does:** it doesn't know `Companies` and leaves it alone. Jobs done there don't count toward the wait. Nothing is lost.

## 6. The contracts

**A contract is three visits.** Where there's one visit in the table, it's done three times. All the stops are jobs that customer already calls about.

| Kind | Contract | Signs | The visits | Pay a visit | Can be signed at |
|---|---|---|---|---|---|
| **Grounds** | `FernwayProperties` (first) | Mr. Langford | WillowYardsOneToThree, FourToSix, SevenToNine; then LindenCourtyard, LindenBeds, LindenParking; then TownhomeLawn, TownhomeGardens | $845, $785, $405 | 17 to 20 |
| | `NewPark` | Mr. Langford | Park Paths, Park Lawns | $660 | 17 to 22 |
| | `CityParks` | Ms. Tran | BandstandLawns, TrailGrounds | $750 | 17 to 20 |
| **Cleaning** | `CommunityCenter` (first at 17) | Mr. Collins | CenterLobbyWindows, CenterClassroom, CenterTestRoom | $905 | 17 only |
| | `CommunityCenterOpenHouse` (first from 18) | Mr. Collins | CenterTestRoom, then CenterOpenHouse | $810 | 18 to 22 |
| | `TravelCenter` | Mr. Dawson | TravelCenterInside, TravelCenterGrounds | $785 | 17 and 18 |
| **Property** | `TownHallLanes` (first at 17 and 18) | Mrs. Bennett | TownHallGrounds, CommerceBikeLanePainting, GatewayBikeLanePainting | $630 | 17 and 18 |
| | `TrailAndSquare` | Ms. Tran | CreekTrailLeaves, Square Wash | $500 | 17 to 19 |
| | `TownHallSquare` (first from 19) | Mrs. Bennett | TownHallCare, Sitting Area Care | $690 | 18 to 20 |

**Which are offered:** the kind's first contract, alone, until it's been finished or ended once. After that up to two: those that can be signed at the player's level, the one finished least often first, then in
this order. The customer's stars count, as for a call.

**What an owner makes an hour with each, over players today** (Department 05's simulator, measured times where they exist; the two figures are 95 and 60 seconds between jobs):

| Contract | 17 | 18 | 19 | 20 |
|---|---|---|---|---|
| Fernway's properties | +7%, +4% | +7%, +4% | +7%, +4% | +7%, +4% |
| The new park | +6%, +4% | | | +7%, +4% |
| The city's parks | +8%, +5% | | | +8%, +6% |
| The Community Center | +9%, +6% | +9%, +6% | +9%, +6% | +10%, +6% |
| The Travel Center | +9%, +6% | +9%, +6% | | |
| Town Hall and the bike lanes | +5%, +2% | +4%, +2% | | |
| The creek trail and the square | +3%, +1% | | +2%, +1% | |
| Town Hall and Bridge Square | | +6%, +4% | +6%, +4% | +7%, +4% |

(An empty box wasn't run, or can't be signed.)

- **All of them stay inside what Julie was told,** 1% to 9% more, give or take a point.
- **Tried and left out:** the corner shop's Open the Shop and Stock the Shelves ($310 a visit), because an owner would make 2% to 3% **less** than players today; and Maplewood's The Green with Park
  Lawns and Loop ($875 since The Green's new pay), at 7% to 11% more. Park Lawns and Loop's pay isn't settled yet either.
- **Order inside a visit:** at the Community Center the leaves come off the front walk before it's washed. The rest go by the nearest free stop.
- **Written already:** Fernway's, the Community Center's, Town Hall and the lanes, and the Travel Center's. **Waiting for jobs still to be built:** the new park (Level 17), the trail and the square
  (Square Wash, 17), and Town Hall and Bridge Square (Sitting Area Care, 18).
- **If a job's time is measured and its pay changes,** the contract's follows by itself. The table above is run again before opening.
- **The gap: Cleaning has one customer from Level 19, and Property Care one at 20.** Two contracts at once is approved for 19. The first three ideas in `JOB_IDEAS_LEVELS_19_20.md` are chosen to fill it.

## 7. The tests I'd want

- Every refusal above, in its order, and each paid step tapped twice.
- Leaving the game between any two steps, and an error thrown at each save update: the money and the company always agree.
- An old save, a save with every part missing or broken, and one with a kind, contract and unit nobody knows: opened, saved, and unchanged where it's unknown.
- The wait: three jobs, one of them a whole property; signing and ending ten times in a row; `Skip` straight after `Start`; leaving and coming back.
- The books against the Wallet, over 2,000 jobs in random order: the same total every time.
- A name: too short, 21 letters, other alphabets, only spaces, one the filter changes, the filter down when registering, and down when the save opens. **Roblox's filter does nothing in Studio, as far as I
  know,** so the real one has to be tried in Grind Line Test.
- Two players with the same unit and the same contract.
- **With the switch off:** nothing in `Companies` is read or written, and every call rings as it does today.

## 8. What's built, and what changed from the design (Gameplay, 2026-12-31)

| File | What it is |
|---|---|
| `Config/Companies` | The kinds, the ready names, the nine contracts, every stop's short name, the prices, the call, the greetings |
| `Util/CompanyRules` | Every rule, and the save put right each time it's read. No Roblox in it |
| `Services/CompanyService` | The steps, the name filter, Mr. Langford's call, the desks, what the phone is told |
| `CallService`, `JobService` | The mark on the call (`visit`), in place of `stopOf`; the books in the same save update that counts the job |
| `PropertyService`, `MessageService`, `EconomyService` | A property under contract doesn't ring; one thank-you a visit; today's company name in the Wallet's lines |
| `tests/company.luau` | 26 tests: section 7's list and five for employees, on the game's own jobs, calls, properties and money |
| `tests/companyserver.luau` | Now the real service, so Department 12's 32 page tests run on it |

**The answers to section 1:** 1 yes; 2 a mark on the call; 3 yes; 4 as proposed (an even split goes to the first kind, so the Travel Center's windows are Cleaning); 5 yes; 6 as listed.

**The save and version 174.** Nothing is saved before a player answers Mr. Langford or registers, and there's no new save version. Version 174 never reads `Companies` and hands it back as it was. It pays and
counts a contract's job as an ordinary one; only the wait and the books stand still meanwhile.

**Changed or added**

1. **Roblox checks one typed name a minute for each player.** So there's one more refusal, `Soon`: "You can check another name in 40 seconds, or pick a ready one". **Approved by Julie, 2027-01-01** (item 18).
2. **`Ended`** is saved beside `Finished`, because "ended once" had no place. The first contract is alone until that kind's first one was finished or ended. Leaving the last visit counts as ending it.
3. **Anything unknown leaves the whole company alone,** not just that part: every step is refused, no job counts, and the phone says it's safe.
4. **Shorter stop names** in the contracts' lists, 26 letters at the most ("Restrooms, store, windows"). **Approved by Julie, 2027-01-01** (item 18).
5. **A whole property with a stop under contract** doesn't ring, isn't at Mr. Langford's desk and can't be called back. At his desk he then says today's "Nothing needs doing right now" line.
6. **An order inside a visit is preferred, never a must:** if the first stop is taken, the other one may start. The Travel Center's inside goes before its forecourt, as the leaves do before the wash.
7. **If the books ever failed,** the job still ends and is paid once. The stop then isn't ticked off.
8. **A number in the save, `Needs`** (built 2026-12-31, Executive Development's yes). `Companies.SAVE` is how much of a company this server knows: 1 today. A later version that saves more writes its own number on the
   company and raises `SAVE`; a server that knows less then leaves that company alone, as in 3. Nothing writes it today.
9. **A kind is at the registration desk only when this player could sign one of its contracts** (built 2026-12-31, Executive Development's yes). "First contract" names the one they'd really be offered.
   - A kind that opens later shows its small line only if it will have a contract at its level. **So "Car Care · Level 18" isn't there until Car Care's contracts are written and their jobs are open.**
   - An owner's own kind always stays in the list. Changing to another kind follows the same rule.
   - Stars count too: the Community Center asks for 3.
   - With only Level 16's jobs open, a player at 19 or 20 would find Grounds Care alone. Cleaning and Property Care need Level 17's jobs there.
10. **An employee's job, switched off** (built 2027-01-01, for Julie's decision that the player gets all of its XP: `APPROVALS_2027-01-01.md`, item 11). It's `COMPANY_HIRING.md` sections 3, 4, 7 and 10,
    without hiring: nobody can be hired yet, so no save has an employee.
    - **Picked and saved when a visit begins,** in the same update. Coming back never brings a better one.
    - **Done with the visit's last stop,** in the update that ends the visit: 75% of its pay, all of its XP, the books, the wall and the Wallet's line, together. So leaving, quitting, "Carry on later", a rejoin or a second
      tap can't bring either twice. Leaving the rest of the visit or ending the contract gives nothing.
    - **Only cash and XP.** Skill, stars, tips, weekly goals, job counts and lifetime earnings stay the player's own work.
    - **The reward card's XP stays the player's own stop's,** and its level counts both, so a level reached with an employee's XP shows there and then.
    - **For the pages:** `noted.team` has `person`, `name`, `jobId`, `npcId`, `pay`, `wage`, `kept` and `xp` for each, side by side, as Department 12 asked. What a begun visit shows of them comes with hiring.
    - **Two contracts at once (from 19): one visit at a time** (Executive Development, 2027-01-02). While one contract's visit is under way, put aside too, the other's can't begin: `Start` answers `Visit`, "Finish this
      visit first". After it, both wait for three other jobs, and the player chooses whose visit comes next. Leaving a visit or ending its contract keeps the same wait (`CompanyRules.mayStart`).

**Not there yet**

- **The units.** Until they're built `places.unit` is missing. World adds a service point at each door: `PlaceId = "BusinessUnits"`, `Service = "Unit1"` to `"Unit6"`.
  - **Names agreed with World (2026-12-31), for its builder plan.** One point at each front door, none at the staff door. Door leaves: Models tagged `UnitDoor` (`Unit`, `Door` = "Front" or "Staff", `OpenAngle`;
    a `Hinge` and a `Slab` in each), swinging in. The sign: a part `UnitSign`, tagged so too, with SurfaceGui `Sign` and TextLabel `Name`. The unit's Model is tagged `BusinessUnit`, its floor `UnitFloor`.
  - **Not `HomeDoor`:** `InteriorDraw` looks for that tag. **Not `Door`:** `DoorService` opens those for everybody.
  - **Still to write:** the owner's door, the sign's name and the unit's own inside. "Look at this unit" must then go for that unit's owner, on their own screen: it stands beside the door's own "Open", and Roblox shows one of the two.
- **Hiring (Level 18):** the jobs board, **Hire**, **Let go**, what the phone shows and the person you see. An employee's own job is there (10 above). The design is `COMPANY_HIRING.md`. Gameplay has read it: it can be built, with changes sent to Department 05.
- **Car Care (Level 18)** has no contracts and no ready names. It shows as "Opens at Level 18" before that, and isn't offered from 18 on until it has them.
- **Contracts waiting for jobs:** the new park, the trail and the square, and Town Hall and Bridge Square have jobs that aren't built; the Community Center's two wait for Level 17's and 18's jobs. Each one is offered by
  itself once its jobs can ring. Ready with Level 16 open: Fernway's, the city's parks, the Travel Center, Town Hall and the lanes.
- **The helper** comes along on whole properties' stops. Fernway's contract is made of those, so the helper comes there too, and on no other contract (`HelperService` looks at the job's `stopOf`).
- **Contacts, fixed by Department 12** (on main since 45c1807b): a call's "what it paid" looked for "Job: Lawn Mowing", and a job in the company's books reads "Job, Long Lawn Company: Lawn
  Mowing". So that call showed the standard pay, without the tip.

**For Gameplay, from that reading**

- **Built:** the number in the save and the rule for the desk, 8 and 9 above.
- **With hiring:** raise `Companies.SAVE` to 2, and write `Needs = 2` at the first hire.
- **With Car Care's contracts** (not built): `CompanyService`'s `nearestFree` must ask `JobService.carsReady`, and the stop must hold its cars (`chooseCars`), as a call does. None of the nine contracts today has such a job.

**Before it opens:** its own Studio turn, switched off; then played with the switch on, with two players; and the real name filter tried in Grind Line Test.
