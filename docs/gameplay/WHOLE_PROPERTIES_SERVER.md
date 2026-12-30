# Whole properties: what the server does, and what the phone needs

*(Gameplay Development, 2026-12-28. Level 15, switched off. For Department 12, Transportation & Logistics and QA. The plan Julie approved is
`LEVEL_15_IDEAS.md`, section 1.)*

**State:** in the game since version 154, behind `Levels.LEVEL_15` (off). Department 12's pages for it are ready for version 156, also off. The
leaves and the windows ("What a stop is", below) are on the branch `gameplay/property-work`. (2026-12-29: on main and in Studio, switched off; every stop timed, and fits: `LEVEL_15_BUILD.md`.)

## In short

- A whole property is a list of **stops**. A stop is an ordinary job (`Config/Jobs`, with `stopOf`), so its card, tools, reward, tip and star work as
  they do today. It never rings alone.
- **One call is for all of it.** After each stop the next one starts by itself, about 5 seconds after the reward, with no call.
- **"Carry on later" is free** until the next stop's work begins. The property then waits on the phone. A stop's work never begins in its first 8
  seconds, nor while riding or driving past, so the button can always be tapped. After 5 minutes without getting there, a stop puts itself aside,
  so its homes are free for others.
- **Mr. Langford's desk** has the game's own button, so it works before his figure is made.

| Property | Who | Stops | Pay in all | XP in all |
|---|---|---|---|---|
| Willow Crescent | Mr. Langford | yards 1 to 3, 4 to 6, 7 to 9 | $845 | 615 |
| Maplewood's front yards | Mr. Collins | Oak Lane, Birch Court | $880 | 490 |
| Linden Court Apartments | Mr. Langford | courtyard, flower beds, residents' parking | $785 | 575 |
| Linden Court Townhomes | Mr. Langford | long lawn, 14 front gardens | $405 | 315 |

They take turns in that order. Linden Court's two joined on 2026-12-28 (branch `gameplay/home-grounds`), from Residential's measurements
(`HOME_GROUNDS.md`).

## What a stop is

Julie, 2026-12-28: the properties keep their pay and get more work, leaves and windows at the front yards, until each stop's time fits it. The
call, the stops and their order are as before. Each stop has three steps now, led from home to home:

1. **Mow the front yards,** as before.
2. **Clear the leaves from the walks** (on Willow Crescent, the driveways too), with a pile beside each at the street end.
   Not over the fresh lawn: the leaves lie on the paving.
3. **Wash the front windows,** the ground floor's, along the street from the end nearer the player, each once. **There's no wiping step:** the film
   dries clear by itself after about a second. A wipe would be the whole street walked again, about 30 seconds a stop, and there's no room for
   that and the leaves in the time the pay is for.

| Stop | Pay for | Mowing, measured | Paving blown clean | Windows | Marks | Stood at |
|---|---|---|---|---|---|---|
| Willow Crescent 1 to 3 | 150 s | 88 s | 3 walks, 3 driveways | 6 | 81 | on the porch, 2.5 out |
| Willow Crescent 4 to 6 | 120 s | 71 s | 4's walk, 5's and 6's driveways | 6 | 81 | on the porch, 2.5 out |
| Willow Crescent 7 to 9 | 135 s | 78 s | 7's and 8's walks, 3 driveways | 6 | 81 | on the porch, 2.5 out |
| Maplewood: Oak Lane | 210 s | 146 s | 4 walks | 12 | 86 | the lawn before the beds, 6 out; some on a porch |
| Maplewood: Birch Court | 210 s | 151 s | 4 walks | 14 | 72 | the same |

- **The windows** are every pane on the front of the house, 1.5 wide and 2 high or more, that can be reached from outside. At Willow Crescent
  they are Residential's 18 (`HOME_GROUNDS.md`, section 3), with the same places to stand. Nobody stands in a flower bed, and nobody goes in.
- **Every stop is timed in Studio and fits its approved time (2026-12-29,** `LEVEL_15_BUILD.md` "All the rest"). To get there: fewer leaves on the
  paving (`leafShare`), a cut 2.05 wide for 1.9 at Willow Crescent 4 to 9 and Birch Court (`cut`), and fewer patches on Birch Court's windows
  (`paneCell`). The pay didn't change.
- **The way onto a porch:** the gold trail goes up the steps and along the porch to its windows (`Config/Porches`: Willow Crescent's nine homes, and
  7 Birch Ct, 12 and 18 Oak Ln). A porch's windows are washed from the porch: the washer reaches 5.4 studs, and the lawn begins 11 out, behind
  the railing and the flower bed.
- **Three walks on the crescent are left out: 5's, 6's and 9's** (Residential's count, 2026-12-28). The last 6 studs of every walk and driveway
  there lie under the ramp up to the sidewalk, and these walks are hardly longer: 6's has room for no leaf, 5's and 9's for about one. 6's pile
  would also have stood 0.2 from its flower bed's edge. So yards 4 to 6 have 5's and 6's driveways instead, 55 and 60 clear places.
- **Maplewood's standing places** are played through in Studio (2026-12-29): all 26 windows are washed from where the guide stands the player.

### Linden Court's five stops

The approved plan's work and pay, two steps each. **The times are measured in Studio (2026-12-29), two runs each.**

| Stop | 1. | 2. | Pay for | Measured |
|---|---|---|---|---|
| **Apartments:** courtyard | blow the leaves under its five trees (206) | mow the lawn (1,046 marks) | 150 s, $315, 225 | 146 and 146 s |
| Flower beds | pull the weeds in both entrances' four beds (62) | water every plant in them (43) | 120 s, $250, 185 | 113 and 125 s |
| Residents' parking | pick up the litter in the 14 spaces, 2.7 apart | wash the walk beside them (131 patches) | 105 s, $220, 165 | 100 and 100 s |
| **Townhomes:** long lawn | blow half the leaves under its six birches | mow the lawn, 2.4 a cut | 75 s, $155, 130 | 79 and 71 s |
| 14 front gardens | weed them and the lawn's two end beds (54) | water every plant (52) | 120 s, $250, 185 | 124 and 122 s |

- **The leaves come first here, before the mowing:** they lie on the grass, not on paving. The plan says "rake"; it's the blower, as on every lawn.
- **No plant comes out or moves.** Weeds stand among the plants, and each plant is watered where it is.
- **The front gardens are railed off,** so they're worked over the railing, from the walk. The pin and the trail lead along the walk, never into a
  garden (`Config/Beds`, `over`). All 70 places were checked in Studio for somebody wide to stand.
- **The residents' parking is the car care jobs' too** (Levels 17 to 19): while a customer's car stands there, that stop waits, and the other way
  round.
- **Every weed and plant is reached over the railing from the walk** (played through on 2026-12-29 with a tall character, no hop and nobody lifted).

## What each screen gets

### The call: `CallUpdate`, `ringing.property`

Only on a property's call. `jobId` is the stop it starts with, the nearest one that's free.

```lua
property = {
	id = "WillowCrescent", name = "Willow Crescent", npcId = "Langford",
	stops = { { jobId = "WillowYardsOneToThree", name = "Yards 1 to 3", pay = 315, xp = 225, done = false }, ... },
	done = 0, of = 3,
	pay = 845, xp = 615, -- all stops, before tips
	left = 845,          -- the stops not done yet
}
```

Accept and Decline are the same as for any call. A missed or declined one can be called back.

### The job card: `JobUpdate`, `info.stop`

Only while the job is a stop.

```lua
stop = {
	id = "WillowCrescent", name = "Willow Crescent",
	stop = "Yards 4 to 6",  -- this one
	at = 2, of = 3,         -- "Stop 2 of 3", in the order they're done
	total = 845,
	free = true,            -- on the way: "Carry on later" takes Quit's place, and costs nothing
}
```

- **"Carry on later"** on the card: `JobCommand:FireServer("Later")`. A notice then says "The rest waits on your phone  ·  carry on any time". "Quit" does the same while `free` is true, so an old card can't cost a star.
- **While `free` is true, nothing waits for the job:** level-up cards, messages and invitations come. A phone page that hides things because
  `JobUpdate` isn't nil should look at `info.stop.free` too. Joining a run or an event is the exception: it still needs "Carry on later" first, and
  the trail leads to the stop, so the run club's banner and Directions wait as on any job.
- **Joining a run or an event** still needs the player to be off the job, so nobody is signed in just by walking past one. Accepting a friend's
  invitation to an event puts the stop aside by itself.
- Any window step also sends `info.count = { windows = 20, done = 7 }`, and the last ten pieces of a sweep or litter `{ left = 6 }`; so does every
  `JobProgress`, as its sixth argument (`WINDOW_AND_SWEEP_ROUTES.md`). nil: the percentage.

### The reward: `JobReward`, `stop`

The same `stop`, for the one just finished: `at` of `of` are done. When `at == of`, the property is finished and `total` is what all the stops
paid, before tips.

### How it stands: `GetProperty` and `PropertyUpdate`

`GetProperty:InvokeServer()` returns the view, or nil before the save has loaded and while Level 15 is off. `PropertyUpdate` sends
`(why, view, extra)`.

```lua
view = {
	open = property or nil, -- as on the call, with `done` true for finished stops
	waiting = true,         -- show it at the top of the Grind Line app, with "Carry on". Also during another job
	desk = { met = true, regular = "Yes" | "No" | "", mayAsk = true },
}
```

| `why` | `extra` |
|---|---|
| `"State"` | nothing; sent after every change, `waiting` included |
| `"Call"` | Mr. Langford is calling to ask the player over: `{ visit, npcId, line, seconds }`. nil: his call is over |
| `"Desk"` | his card, at the desk (below) |

### What the phone sends: `PropertyAct:InvokeServer(action, value)`

It returns `{ ok = true, ... }`, or `{ ok = false, reason, message }`. Show `message`: there's no notice besides it. (When the next stop should follow
by itself and somebody's at every one that's left, a notice says so.)

| Action | From | What happens |
|---|---|---|
| `"CarryOn"` | the app, or his card | the nearest free stop starts. Refused during a job, a ringing call (his too), a run or a course |
| `"Later"` | the app | as on the job card |
| `"GiveUp"` | the app | the rest is dropped, free. Refused during any job. Finished stops stay paid |
| `"Heard"` | his call | **send it as soon as his call is drawn.** He counts as having asked only then |
| `"Come"` | his call | calls wait up to 3 minutes. Returns `place = "Fernway"`: start the guide to it (`Messages.PLACES`) |
| `"NotNow"` | his call | the call ends, and nothing else changes |
| `"Take"` | his card | takes the property he offers, as if by phone |
| `"Regular"`, `"Yes"` or `"No"` | his card | the work regularly, or not |
| `"Close"` | his card | the card is closed: calls carry on |

If his call never gets a "Heard" twice, his message goes to Messages without it. So nothing breaks before the phone draws it.

### His card

```lua
extra = {
	npcId = "Langford",
	ask = "You know your lawns. Do you want this work regularly?", -- or nil: Yes and No
	offer = property,     -- or nil: Take, or Not now
	line = "All nine front yards need mowing. ...", -- with an offer
	carryOn = true,       -- theirs is waiting: "Carry on"
	message = "Nothing needs doing right now. He'll call when something does", -- nothing to take
}
```

From Landscaping Level 8 the answer can be changed at any visit: `view.desk.mayAsk` says whether, and `view.desk.regular` which it is now.

## When he calls

- **The first whole property** comes within the first three calls at Level 15. If the player hasn't met Mr. Langford, that call is his invitation
  to come by. His words also stay in Messages, with a Directions button.
- **After that** 7 to 11 ordinary calls come between two properties (1 call in 10), or 3 to 5 for a player who said yes (2 in 10). Never while one is
  being done.
- **At his desk** his first property is there whenever the player comes. After that: one he has called about that they've never had (they may have
  turned the call down), or the next one when it's due. So walking up doesn't bring more of them than the phone does, now that he has three.
- **A player who's always driving** when he'd call gets his words as a message instead, after two tries. No other property rings before he has
  asked.
- **The work regularly** is offered once, from Landscaping Level 8, after the player has met him or done a property for him. Never to a player
  whose Preferred Work is something else.

## What's saved

`data.Properties` (`Util/PropertyRules`): the property that's open, its finished stops by name, the calls still to wait, when each last rang and was
finished, which they've had, whether they've met him, their answer, and which lines about a company have been used. Older saves get it by themselves; the save version
stays. A stop is marked done together with its pay, with nothing in between that could fail.

## Words Julie hasn't seen

Everything Mr. Langford and Mr. Collins say is from the approved plan. These short notices are new:

- "Somebody's working at every stop that's left. Try again in a few minutes"
- "Nothing needs doing right now. He'll call when something does"
- "Mr. Langford has work for you from Level 15"
- "The rest waits on your phone  ·  carry on any time"

## Still to do

| What | Who |
|---|---|
| The call, the card, the reward, "Carry on" and his card | Department 12 |
| The strip shown while driving, with a property's call on it | Department 12, checked by Transportation & Logistics |
| Mr. Langford at his desk (Julie sees him first) | World and Interior Design |
| In Studio: the time of each stop, yards 3 to 9's marks, the way up office B's stairs on foot and on a phone | Gameplay |
