# The pay and XP framework (Gameplay, 2026-12-20)

**For Julie's one approval** (her directive of 2026-12-20, section 2; the report's item 7). Once
it's approved, every job priced by it goes into config without asking her. Only exceptions and
changes to the rules go to her. Checkpoint 1's measured times (slot 12h) are its first data.

Rerun with `lune run tools/pay-xp/framework` (reads `Config/Jobs`, changes nothing).

## The rules

1. **Time is measured, and pay and XP come from it.**
   - Each job's work time is measured in the place with the standard tool, rounded to 15 s.
     A delivery or courier round's riding by bike is part of its time.
   - QA's end-to-end run of each job checks it.
   - Every job is 70 s to 5 minutes.
2. **Pay: $125 a measured minute** (approved 2026-12-15).
   - Nothing on top: no travel allowance and no new-customer bonus.
   - The quality tip stays as it is.
3. **XP: 70 a minute of the job, counting 25 s for its call and handover.**
   - XP is set apart from pay (Julie, 2026-12-19).
   - **+10% for each factor, at most +30%.** The factors come from the job's own config:
     - **steps:** two or more kinds of work, or three or more stops;
     - **gear:** equipment beyond the free kit (a bike's cargo, a required item, later a vehicle);
     - **qualification:** a qualification is needed.
   - The 25 s is the time every job spends on its call and reward card. Without it, a short job
     earns less XP a minute than a long one.
4. **The Maplewood check.**
   - Every Westbridge job earns at least 10% more XP a minute, all in, than the best Maplewood job
     a Level 11 player is offered.
   - "All in" counts the wait for the call, answering, travel and the reward card.
   - Maplewood's pay and XP are never reduced.
   - The tool fails if any job misses the check.
5. **Equipment and skills make work faster, never cheaper.**
   - Pro tools, a bike, cargo and skills raise what a player earns an hour.
   - They never change a job's pay or XP, because times are measured with the standard kit.
6. **Commercial and residential: the same rate a minute.**
   - Responsibility shows through the level (11 keeps businesses up, 12 starts running them) and
     the factors.
   - Westbridge's homes are priced the same way when they open.
7. **Work left part done** (decision 4, the two-minute obstruction):
   - pay is in proportion to the verified work, rounded down to $5;
   - nothing for waiting, no tip and no star;
   - work already paid for is never paid again.

   **Partial XP (my recommendation for the separate review):** XP in the same proportion, only
   when all of these hold:
   - the server saw the job's area blocked for the full two minutes;
   - the vehicle wasn't the player's own or a party member's;
   - at least a quarter of the work was verified;
   - at most one returned job a customer an hour counts.

   Until Julie decides, a returned job gives no XP.
8. **What still goes to Julie:**
   - a job outside 70 s to 5 minutes;
   - a factor not listed here;
   - any change to Maplewood's pay or XP;
   - any change to these rates.

## Six Level 11 jobs priced again (2026-12-24)

Their times came from old measurements at a low frame rate. Measured again in Studio at 60 fps, they take far less.
**Julie: "cut the pay".** Pay and XP are the framework's at the new times. No work was added.

| Job | Time | Pay | XP |
|---|---|---|---|
| Sawyer's forecourt leaves | 240 → 30 s | $500 → $65 | 310 → 65 |
| Produce Forecourt Wash | 195 → 60 s | $405 → $125 | 255 → 100 |
| Travel center's Forecourt Wash | 180 → 45 s | $375 → $95 | 240 → 80 |
| Produce's frontage leaves | 150 → 30 s | $315 → $65 | 205 → 65 |
| Harvest's strip leaves | 150 → 30 s | $315 → $65 | 205 → 65 |
| Town Hall's forecourt leaves | 75 → 15 s | $155 → $30 | 115 → 45 |

All six are under the shortest job, 70 seconds, so they stay as Julie's exception until Level 13's outside jobs take
their place. Their skill points haven't changed. The table below is from 2026-12-20, before this.

## Level 12's eight new jobs (2026-12-24)

Each one played and timed in Studio at 50 to 58 fps, then priced by the rules above, with one XP factor (several
kinds of work). None needs an exception: all are 70 seconds or more.

| Job | Measured | Counts as | Pay | XP | Main skills |
|---|---|---|---|---|---|
| `StarLaundrySweep` | 91.7 s | 90 s | $190 | 150 | 75 |
| `BrightwaterSweep` | 71.6 s | 75 s | $155 | 130 | 65 |
| `LakesideSweep` | 78.4 s | 75 s | $155 | 130 | 65 |
| `CopperSpoonSweep` | 80.2 s | 75 s | $155 | 130 | 65 |
| `WillowYardOne` | 82.8 s | 90 s | $190 | 150 | 75 |
| `WillowYardTwo` | 72.9 s | 75 s | $155 | 130 | 65 |
| `TruckStopCleaning` | 94.5 s | 90 s | $190 | 150 | 75 |
| `CarTrunkOrders` | 73.0 s | 75 s | $155 | 130 | 65 |

Level 11's West Lot Cleanup was timed again round the customers' five cars: 75.7 s, so its $155 and 115 XP stay.
Its pieces are now picked up by hand, about one a second.

## What it gives today

Framework: $125 a measured minute; 70 XP a minute of the job with 25 s for its call and handover; +10% XP a factor (at most +30%).

| Job | Level | State | Time | Factors | Pay now → framework | XP now → framework | XP a minute, all in |
|---|---|---|---|---|---|---|---|
| `ExteriorDetail` | 11 | playable | 150 s | steps | $315 → $315 | 125 → 225 | 77.8 |
| `ForecourtWash` | 11 | playable | 180 s (measured) | – | $375 → $375 | 150 → 240 | 70.8 |
| `FrontageLeaves` | 11 | playable | 150 s (measured) | – | $315 → $315 | 125 → 205 | 70.9 |
| `StorefrontWindows` | 11 | playable | 150 s | steps | $315 → $315 | 125 → 225 | 77.8 |
| `TownHallDocuments` | 11 | playable | 120 s | – | $250 → $250 | 100 → 170 | 71.1 |
| `TownHallLawn` | 11 | playable | 210 s; **73 s** measured 2026-12-28 | – | $440 → $440; **$155** (Julie, 2026-12-28) | 175 → 275; **115** | 70.7 |
| `WarehouseSweep` | 11 | playable | 120 s (measured) | – | $250 → $250 | 100 → 170 | 71.1 |
| `YardCleanup` | 11 | playable | 120 s | – | $250 → $250 | 100 → 170 | 71.1 |
| `HarvestAisleSweep` | 11 | built, pending | 90 s (measured) | – | $155 → $190 | 65 → 135 | 71.4 |
| `HarvestStripLeaves` | 11 | built, pending | 150 s (measured) | – | $250 → $315 | 100 → 205 | 70.9 |
| `JunctionForecourtLeaves` | 11 | built, pending | 75 s (measured) | – | $155 → $155 | 65 → 115 | 70.1 |
| `ProduceForecourtWash` | 11 | built, pending | 195 s (measured) | – | $625 → $405 | 250 → 255 | 70.0 |
| `ProduceRackSweep` | 11 | built, pending | 135 s (measured) | – | $220 → $280 | 90 → 185 | 70.0 |
| `SawyerForecourtLeaves` | 11 | built, pending | 240 s (measured) | – | $375 → $500 | 150 → 310 | 70.6 |
| `TownHallForecourtLeaves` | 11 | built, pending | 75 s (measured) | – | $345 → $155 | 140 → 115 | 70.1 |
| `TownHallSweep` | 11 | built, pending | 75 s (measured) | – | $220 → $155 | 90 → 115 | 70.1 |
| `CateringDrop` | 12 | playable | 150 s | – | $315 → $315 | 125 → 205 | 70.9 |
| `DryGoodsRun` | 12 | playable | 150 s | – | $315 → $315 | 125 → 205 | 70.9 |
| `EventSetup` | 12 | playable | 240 s | steps | $500 → $500 | 200 → 340 | 77.4 |
| `GarmentCollection` | 12 | playable | 150 s | – | $315 → $315 | 125 → 205 | 70.9 |
| `HartwellRestock` | 12 | playable | 150 s | – | $315 → $315 | 125 → 205 | 70.9 |
| `KitchenSupply` | 12 | playable | 90 s | – | $190 → $190 | 75 → 135 | 71.4 |
| `LinenDelivery` | 12 | playable | 150 s | – | $315 → $315 | 125 → 205 | 70.9 |
| `MarketRestock` | 12 | playable | 150 s | – | $315 → $315 | 125 → 205 | 70.9 |
| `ShopParcels` | 12 | playable | 150 s | – | $315 → $315 | 125 → 205 | 70.9 |

| Maplewood job (Level 11's window) | Level | Pay | XP | Time (config) | XP a minute, all in |
|---|---|---|---|---|---|
| `HomeCleaning` | 9 | $300 | 120 | 90 s | 61.3 |
| `PressureWashing` | 8 | $250 | 100 | 75 s | 58.5 |
| `FencePainting` | 7 | $200 | 85 | 60 s | 58.3 |
| `CenterGardening` | 9 | $400 | 160 | 150 s | 54.1 |
| `HouseCleaning` | 6 | $175 | 75 | 60 s | 51.4 |
| `GroundsGardening` | 6 | $175 | 75 | 75 s | 43.9 |
| `MixedRoute` | 10 | $225 | 100 | 130 s | 38.1 |
| `HardwareRoute` | 6 | $100 | 45 | 75 s | 26.3 |
| `GroundsMowing` | 7 | $225 | 95 | 210 s | 24.0 |

**The Maplewood check:** Westbridge's lowest is 70.0 XP a minute (`ProduceForecourtWash`); Maplewood's best is 61.3 (`HomeCleaning`): +14%, passes (at least +10%).

- **The 17 playable jobs keep their pay.** Their pay was already $125 a minute of their approved
  time; their XP rises.
- **The three reference jobs** (Junction's sweep, Mr. Ortiz's leaves, the Travel Center wash)
  calibrate the measurements, so their approved times are their measured times.
- **Checkpoint 1's 8 move to their measured time.**
  - Mr. Ortiz's forecourt wash is quicker than planned (195 s, not 300 s): $405.
  - Mrs. Bennett's forecourt leaves are 75 s, not 165 s: $155. Only 61 leaves are on the brick,
    and none on the strip by the portico. QA checks that in play; if leaves are added there, the
    job is measured again.

## The one decision for Julie

**Level 11 gets quicker to finish.**
- Today a Level 11 player earns about 43 XP a minute, Westbridge and Maplewood calls together
  (QA's simulator: 70% of calls are Westbridge's). So the 3,000 XP to Level 12 takes about
  69 minutes of play.
- With the framework it's about 66 XP a minute, so about 46 minutes.
- If Level 11 should last as long as today, the way to do that is to raise 11 → 12 (for example
  to about 4,500 XP, her curve), not to give Westbridge less XP than Maplewood.

## Where the figures come from

- **Westbridge's times:**
  - checkpoint 1: measured in slot 12h;
  - the 17 playable jobs: their approved times. QA's end-to-end runs check each one.
- **Maplewood's times:** its config times, not measured.
  - Gameplay measures its five best (home cleaning, pressure washing, fence painting, center
    gardening, house cleaning) the same way at its next Studio turn.
  - If they're slower, the margin only grows. Rule 4 holds either way.
- **The time around each call:** from the approved earnings comparison
  (`docs/world/WESTBRIDGE_EARNINGS_COMPARISON.md`). It's 8.5 s waiting, 4 s answering, 5 s on the
  reward card, and travel by bike of 10 s in Maplewood and 6 s in Westbridge.
- **Real play:** MetricsService already sends each job's real time to Creator Hub Analytics. A
  screenshot of that dashboard would replace the estimates, but nothing waits on it.
