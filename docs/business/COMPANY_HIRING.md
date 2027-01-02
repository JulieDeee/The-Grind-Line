# Hiring at Level 18: what the player does, and what the game does

Department 05, 2026-12-31. **On paper only: nothing here is built.** Gameplay read it the same day: everything can be built, and what it found is worked in. It fills in what `COMPANY_STEP_1.md` section 8 leaves open ("The steps wait for a design").

**Julie has decided** (`docs/world/APPROVALS_2026-12-31.md`, item 13, and `APPROVALS_2027-01-01.md`, items 6, 11, 15 and 18): two employees at the most, the first at 18 and the second at 20; $2,500 to hire; they work only while the player works; their job's full XP goes to the player;
the employee keeps 25% of their stop and the company 75%; $315 at the most for a stop; the people are Ben, Nora and Ruth (section 2);
they come along when a visit starts and walk off to their own stop (section 5); swapping somebody is free (section 6); and every new word about hiring (`WORDS_FOR_JULIE_LEVEL_18.md`, sections A and B).

**Julie still decides:** opening Level 18.

## 1. What the player does, step by step

| | The player | The game |
|---|---|---|
| 1 | Reaches Level 18 with a company | The Business app's first page says "You can hire somebody now", with **Show me the way**. It only says so when they have the $2,500 and no visit is waiting |
| 2 | Goes to the jobs board in the Enterprise Center and opens the card | Three people to choose from, and the five approved sentences about what an employee does |
| 3 | Picks one, taps **Hire for $2,500**, then **Yes, hire** | The cash goes once. "Ben starts with your next visit" |
| 4 | Starts the next contract visit, as always | The server picks Ben's stop and saves it. "Ben's stop: Commons Flower Beds, for Ms. Tran" |
| 5 | Begins work at the first stop | Ben steps in beside them, stays a few seconds, and walks off to his own stop |
| 6 | Does their own stops, as always | Nothing else changes. The visit's page shows Ben's stop under theirs |
| 7 | Finishes the visit's last stop | In the same moment Ben's stop is done and paid. "Ben finished Commons Flower Beds" and under it "$210 for the company · +205 XP" |
| 8 | Looks in the Business app | Team: "14 stops · brought in $2,310 for the company". Books: what came in, the wages, what was kept |

- **Only at the jobs board,** as registering is only at its desk. The phone shows the way there; it doesn't hire.
- **A company is needed, a unit isn't.** An open contract isn't either, but an employee only works on contract visits, so the card for a player without one adds "Sign a contract first, so there's work to do" and
  still lets them hire.
- **Hiring in the middle of a visit** is fine. The new person starts with the next one.
- **Every player can have the same Ben,** as they can have the same unit. Nobody is ever taken.

## 2. Who they are (approved by Julie, 2027-01-01)

Three people who exist already as townspeople. Nothing new is made or uploaded. The picture: `captures/helper-look-2026-12-30/1-five-townspeople.jpg`.

| Name | In the picture | Who it is now (`Config/Pedestrians`) |
|---|---|---|
| **Ben** | Second from the right: navy hoodie, gray trousers, short beard | `ManHoodie` |
| **Nora** | In the middle: mustard cardigan, blue jeans, short blonde hair | `WomanCardigan` |
| **Ruth** | Second from the left: rust jacket, olive trousers, dark curly hair | `WomanTote` |

- **First names,** because every customer is a Mr., Mrs. or Ms. So a player always knows who works for them and who they work for. No customer, and nothing else in the game, has these three names.
- **The man in the green vest is the helper** (approved with them). The helper and an employee never look the same.
- **They're equal.** Same price, same work, same pay. The choice is only who the player likes.
- **Their faces on the phone** come from the same bodies. How that's drawn is Department 12's call; a picture that needs an upload needs Julie's yes first.
- **Honestly:** these three also walk round Maplewood as townspeople, so a player could pass somebody who looks like Ben. Most contract work is in Westbridge, where they don't walk.

## 3. The employee's stop

**An employee takes the smaller jobs the player has grown past.** That's a change from the plan, which said "an ordinary-size job". At Level 20 almost none of a Grounds Care owner's own calls pay $315 or less, so
there would be nothing to give. It also leaves the player's own calls alone.

**What an employee can be given:** a job that is
- of the company's kind (never an event, never part of a whole property),
- opened at Level 13 or later, and not above the player's level,
- approved and open,
- between **$220 and $315**.

| Kind | How many | On average | The company keeps | For example |
|---|---|---|---|---|
| Grounds Care | 10 (9) | $241 | $181 | Commons Flower Beds $280, Welcome Sign Garden $250 |
| Cleaning | 23 (22) | $261 | $196 | The Academy's floors and windows $315, Spa $250 |
| Property Care | 9 (8) | $251 | $188 | 1 Willow Crescent's yard and fence $315, Gateway Drive bike lane $220 |
| Car Care | 3 (3) | $262 | $197 | Employees' Cars $315, Tow Truck Wash $250, Truck Stop Wash $220 |

(At Level 20, counted with every approved job, open or not. In brackets: those that are written today. Park Paths, Sitting Area Care and Square Wash aren't yet. Car Care's three are written but not open.)

**How it's picked,** by the server, at random, from that list without:
1. any job in an open contract,
2. any job for the visit's own customer, so nobody works twice at the same place,
3. the other employee's job and that job's customer,
4. that employee's last job, if there's another one left.

**Which customer it's for:** one whose level and stars the player has reached, as for signing a contract. If two customers call about the job (Employees' Cars), the server picks one and saves it with the stop.

If nothing is left, that employee sits the visit out and nothing else changes. Checked against the game's own job
list, contract by contract: there are always two to give or more. The one exception is Car Care at 20 with the Travel Center's and the Academy's contracts both open: on the Travel Center's visit the second
employee sits out.

**When:**

| | |
|---|---|
| **It's picked** | When the visit's first stop starts, in the save update that marks the visit begun. So leaving and coming back never gives a better one |
| **It moves along** | With the player's stops. There's no clock and no work going on by itself |
| **It's done and paid** | With the player's last stop of the visit, in the same save update. Not before |

- **No place is taken.** Nobody else has to wait because of an employee, and an employee never waits for anybody.
- **That job doesn't ring** for this player while the visit is begun, so they're never called about the same job. Another job at the same place can still ring, and that's fine.
- **From 19, with two contracts,** each visit has its own stop for each employee, picked when it begins.

## 4. The money

For a stop of $280, the employee's wage is $70 and the company keeps $210 (`Economy.splitPay`). It's 25% of the employee's own stop, never of the visit.

A quarter isn't always a whole dollar. `splitPay` rounds the wage to the nearest dollar, and the company gets the rest: $220 is $55 and $165, $250 is $63 and $187, $315 is $79 and $236.

| | |
|---|---|
| **The Wallet** | + $210: "Company: Commons Flower Beds (Ben)". It doesn't begin with "Job", because the phone's list of calls would take it for the player's own pay |
| **The books** | Came in $280, wages $70. One more job, and a line in the last 20 with its wage |
| **Customers served** | The customer of Ben's stop counts, like any job the company does |
| **Team** | One more stop, $210 more brought in |
| **XP** | All of the job's listed XP goes to the player, as if they'd done it: 205 for the Commons (Julie, 2027-01-01, item 11) |
| **Never** | Skill, stars, tips, a weekly goal, the player's own job counts, or lifetime earnings (the work history calls that what the player earned by working) |

**What it adds an hour,** by `tools/economy/contracts`, with the jobs each kind really has for an employee. Two employees add twice as much.

| One employee, Level 20 | 95 s between jobs | 60 s | A quick player |
|---|---|---|---|
| Grounds Care | $508 | $572 | $727 |
| Cleaning | $541 | $607 | $770 |
| Property Care | $545 | $616 | $782 |
| Car Care | $521 | $582 | $738 |
| **$2,500 is back in** | 4½ to 5 hours | 4 to 4½ hours | 3 to 3½ hours |

- **That's about what the plan first said** ($500 to $600 each, up to $800). The jobs are smaller than it counted, and the company now keeps more of each.
- **An owner with two employees** makes 26% to 34% more an hour than players do today; 34% for a quick player who also has the helper. The plan had 24% to 32%.
- **By Level 20 the first employee has paid for themselves:** about $3,100 brought in by then, for $2,500.
- **The $315 limit still matters.** If every stop paid $315, two employees would add $2,130 an hour for the quickest owner. With this list it's about $1,630. Without the limit it could be $3,600.

**What it adds in XP,** by the same sums. An employee's stop gives about 180 to 190 XP.

| An hour, Level 20 | 95 s between jobs | 60 s | A quick player |
|---|---|---|---|
| No company | 3,260 | 3,780 | 4,810 |
| Owner alone | 3,260 to 3,600 | 3,660 to 4,020 | 4,640 to 5,100 |
| Each employee adds | 500 to 530 | 570 to 600 | 720 to 760 |
| Owner with two | 4,300 to 4,610 | 4,830 to 5,160 | 6,130 to 6,540 |

- **At 18 and 19, with one employee,** an owner makes 15% to 25% more XP an hour than somebody without a company. With two at 20 it's 32% to 41% more (95 seconds between jobs).
- **So hiring does make levels go faster,** for game cash and only while the player works. That's Julie's wish: "the point of a helper and employee is to help YOU advance".

## 5. What you see of them (approved by Julie, 2027-01-01)

**Yes to the helper's person, for one short moment:** when the work begins. The same body, the same walking, the same way of stepping in and fading out as the helper's
(`HelperService`, `HelperController`), with the employee's own look.

| | |
|---|---|
| **At the start** | When work begins at the visit's first stop: they step in beside the player where there's room, stand about 3 seconds, walk away and fade out within about 8 |
| **At the end** | Nobody yet. They would arrive together with the reward card, and the notice already says they've finished. It can come later |
| **Not seen** | At their own stop, between stops, or after coming back to a visit that was put aside. If there's no room beside the player, they're not shown, and nothing else changes |
| **They never** | Touch a spot of the player's job, block the way, take a click, or hold anything up |

- **Why not at their own stop:** the player isn't there to see it, and it would take a whole second job with its own places and tools on every phone. This way there are two extra people at the most, for a few
  seconds a visit.
- **It's the last piece, and hiring doesn't wait for it.** Gameplay can use the helper's body, walking and fading again. New are a clear way to walk off, and a place of their own to step in, because the helper uses
  the same spot. Every contract's first stop is looked at in Studio.
- **The helper stays the helper.** The helper does a third of the player's own work, on whole properties. That includes Mr. Langford's contract, because its visits are whole properties. There, a player with both
  sees both for a moment, then works on with the helper.
- **In the unit:** nobody, until Julie has decided what's inside it.

## 6. Letting somebody go (approved by Julie, 2027-01-01)

**The $2,500 pays for the place, not for the person.** A player can let Ben go and pick Nora for free, as often as they like.

- **Why:** employees cost nothing while nobody works, so the only reason to let somebody go is wanting somebody else. Losing $2,500 over one wrong tap would be harsh, and there's nothing to gain by swapping.

**How:** Team, tap the person, **Let Ben go**. "Let Ben go? You can pick somebody else at the jobs board, for free." **Let go** · Keep Ben.
- **Picking the next one,** at the jobs board: "Nothing to pay. This place is already yours." **Pick Nora**.
- **Not in the middle of a visit:** "Finish this visit first". Leaving the rest of the visit, as today, frees it too.
- **Their record stays.** If Ben comes back, he still has his 14 stops.
- **No money back, ever.**

## 7. Whenever something else happens

| What happens | The employee's stop | The player |
|---|---|---|
| **Carry on later** | Waits, saved | As today. Calls carry on |
| **Goes on a run, rows, or takes a course or an event** | Waits. Nothing moves while the visit does nothing | As today: a visit can't start or go on meanwhile |
| **Quits a stop** | Waits. The visit is still begun | As today |
| **Leaves the game, or the server closes** | Waits, saved with the visit | Comes back to the same visit and the same stop for Ben |
| **Leaves the rest of the visit** | Ends, not paid | The question adds "Ben's stop ends too, unpaid." |
| **Ends the contract** | The same | The same sentence |
| **Stands still** | Nothing happens | Nothing is paid |
| **Changes the company's kind** | The next stop is of the new kind | Only possible between contracts |
| **An employee's job is taken out of the game** | That stop is dropped. The next visit gets a new one | Nothing else changes |
| **The last stops of a begun visit are taken out of the game** | Ends, not paid: the visit is over when the save is read | Keeps what was paid. The next visit comes as usual |
| **Signs a second contract that has Ben's job in it** (from 19) | Goes on as it was | Nothing. It does no harm |

## 8. The second employee, at 20

- **Level 20 is all it needs.** It comes at the same level as the truck, but a player doesn't have to own the truck. Its price isn't decided, and nobody drives it yet.
- **The same card,** with the person who works there marked "Works for you". **Hire for $2,500** again.
- **Before 20** the card and Team say "A second employee: Level 20" (approved). **With two:** "Two is the most for now".

## 9. What the phone shows

| Where | What |
|---|---|
| **Jobs board's card** | Page 13 as approved, with the three people. Before 18 the board says "Opens at Level 18" |
| **Company page** | One more next step, after "Get a place of your own": "You can hire somebody now" · **Show me the way**. From 20 once more for the second |
| **Contracts, a visit not begun** | Under the stops: "Ben does one more stop" |
| **Contracts, a visit begun** | Ben's picture, "Commons Flower Beds, for Ms. Tran", "$210 for the company", "Working while you do" |
| **The job card while working** | Nothing new. It's full already |
| **After the last stop** | One notice for each employee: "Ben finished Commons Flower Beds" and under it "$210 for the company · +205 XP" |
| **Team** | Each person with their stops and what they've brought in; **Let Ben go** when tapped; "A second employee: Level 20" |
| **Books** | The three rows with the wages. An employee's job has their name in its line: "Ms. Tran · Ben · Jan 3" |

Every new sentence is in `WORDS_FOR_JULIE_LEVEL_18.md`, section B, approved.

## 10. For Gameplay: the save and the steps

**The save.** `Team = {}` is there already and nothing has been written to it, so its shape can still change. This replaces the one in `COMPANY_STEP_1.md` section 2:

```lua
Team = {
	Places = { { At = 0, Price = 2500, Currency = "Cash" } },   -- one for each $2,500 paid, two at the most
	People = {                                                  -- everybody who has ever worked here, by person id
		Ben = { At = 0, Here = true, Stops = 14, Earned = 2310, Last = "CommonsFlowerBeds" },
	},
}
Needs = 2                                                       -- on the company, written by the first hire
Contracts.FernwayProperties.Team = { Ben = { Job = "CommonsFlowerBeds", From = "Tran" } }   -- only while a visit is begun
```

- `Earned` is the company's 75%. `Last` is the last job finished, so the next one is different.
- **Put right on reading:** counts as everywhere; never more people `Here` than `Places` (the longest there stay); a visit's `Team` keeps only people who are `Here` and jobs that exist, and is emptied with `Done`.
- **A person this server doesn't know:** the whole company is left alone, as with an unknown contract.
- **A book line has the person too:** `By = "Ben"`, for "Ms. Tran · Ben · Jan 3".
- **`Needs`, and it has to be in before Level 17 opens** (Gameplay's proposal). A server on Level 17's version builds the contracts, the unit, the week and the book lines again when it reads them, and would drop anything
  new inside. So the company carries a number, 1 when it's missing. The first hire writes 2, and a server that only knows 1 leaves the whole company alone. It covers everything that's added later, too.

**The people** go in `Config/Companies`: id, name, look. Never rename an id.

**Two steps more on `CompanyAct`.** As for the others: one save update, the price the phone showed is checked, a second tap changes nothing.

`Hire { person, price }` answers, in this order:

| Reason | When | Words |
|---|---|---|
| `Unknown` | No such person | (as today) |
| `Level` | Below 18 | "Opens at Level 18" |
| `Hired` | That person works here | "Ben works for you already" |
| `Team` | One here and below 20, or two | "A second employee: Level 20", or "Two is the most for now" |
| `NotHere` | More than 14 from the jobs board | "Come to the jobs board at the Enterprise Center" |
| `Changed` | Another price than the server's (0 when a paid place is empty) | (as today) |
| `Funds` | Not enough cash | (as today) |

`LetGo { person }`: `Unknown`, `NotHired` (shown as `Unknown`), `Visit` ("Finish this visit first"). Then `Here = false`.

**In the steps there already**
- **`started`:** the first time a visit begins, each person `Here` gets a stop (section 3). The rules stay without Roblox: the service passes in the random choice.
- **`jobDone`, on a visit's last stop:** each employee's stop is paid, in that same update: the cash, the books, `Served`, `Team`. Work all of it out first and write it last, so an error halfway never leaves half of it.
  `noted.team` tells the phone (with the XP), and `JobService` writes the Wallet's line in the same update, as registering does. Not through `addCash`: that counts as lifetime earnings.
- **The XP, with the same last stop:** the job's listed XP for each employee, given once, the way a finished job's XP is given, so a level-up and XP kept at the highest level work as always. It adds nothing to skill, stars, tips, weekly goals or
  job counts.
- **`skip` and `stop`:** the visit's `Team` goes, nothing is paid and no XP is given.
- **`signedJobs`:** with the employees' jobs of every visit that's begun.
- **The view:** `team = { places, free, price, second = 20, people = { id, name, here, stops, earned } }`, and each begun contract's `team`.
- **The cash isn't "Pay" in the numbers we watch.** A name of its own, please, so the first test shows what employees really bring in.

**The jobs board** is a third entry in `DESKS`: service `EmployeeRecruitment`, place `EnterpriseCenter`, button "Look at the jobs board".

**The visible person:** `HelperService` makes a body from `Helper.LOOK`. It would take the look from outside instead. It's built last, as a step of its own (section 5).

## 11. Ways to cheat, and why they don't work

| The idea | What stops it |
|---|---|
| Begin a visit, leave it, get paid for the employee | The pay and the XP come only with the visit's last stop |
| Leave and come back for a dearer stop | Picked once and saved |
| Leave the visit to get a dearer stop next time | Costs the visit's own pay and three more jobs |
| Let people go and hire again | Moves no money |
| Stand still while they work | They don't |
| Hire just before the last stop | They start with the next visit |
| Tap **Hire** twice, or from far away | Checked again by the server |

## 12. Tests

1. Every refusal above, in its order, and none of them changes the save.
2. Hire: $2,500 once, one line in the Wallet, one place. A second tap changes nothing.
3. A whole visit for each kind: one stop each, $220 to $315, never the visit's customer, never a contract's job, never the other employee's.
4. 1,000 visits for each kind, level and contract: always a stop for each of two employees; never the same twice running while there's another.
5. Paid once, with the last stop: the Wallet, the books, Team and the wall agree to the dollar. In = wages + kept.
6. XP: the employee's job's listed XP, once, on top of the player's own; also when it brings a new level, and at the highest level. Skill, stars, tips, weekly goals, job counts and lifetime earnings are the same with and without employees.
7. Left, put aside, quit, ended, and left the game at every point of a visit, and come back.
8. Let go and replaced for free; back again with the same record; never two at 18 or 19, never three at 20.
9. Two contracts, never both begun (`CompanyRules.mayStart`, 2027-01-02); two players with the same person; a player with the helper too.
10. A save with a person or a job this server doesn't know.
11. A company with `Needs = 2` on a server that knows only 1: left exactly as it was.
12. In Studio: the person steps in and walks off at each contract's first stop, on the smallest phone too, and never stands in a wall.
