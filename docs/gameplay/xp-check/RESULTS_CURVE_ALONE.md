# The XP curve move, checked against save-shaped fixtures

Move: ca5be81 (ca5be81); before: origin/main. Save version before 6, after 6.

**ca5be81 doesn't have Julie's curve yet,** so this run puts it into Config/Levels with no save step: it shows what the curve alone would do to today's saves.

Fields the move may set: DataVersion.

| Fixture | Save | Level today (into / for next) | Level after (into / for next) | C1 no demotion | C2 nothing lost or added | C3 progress | C4 once | C5 levels up | C6 banked XP |
|---|---|---|---|---|---|---|---|---|---|
| M6a | Maplewood, Level 6 just reached | 6 (0 / 180) | 6 (0 / 180) | ✅ | ✅ | ✅ | ✅ | ✅ | – |
| M6b | Maplewood, Level 6, 150 of 180 | 6 (150 / 180) | 6 (150 / 180) | ✅ | ✅ | ✅ | ✅ | ✅ | – |
| M7 | Maplewood, Level 7, 100 of 210 | 7 (100 / 210) | 7 (100 / 250) | ✅ | ✅ | ✅ | ✅ | ✅ | – |
| M8a | Maplewood, Level 8 just reached | 8 (0 / 240) | 7 (210 / 250) | ❌ | ✅ | ✅ | ✅ | ✅ | – |
| M8b | Maplewood, Level 8, 200 of 240 | 8 (200 / 240) | 8 (160 / 500) | ✅ | ✅ | ✅ | ✅ | ✅ | – |
| M9 | Maplewood, Level 9, 150 of 270 | 9 (150 / 270) | 8 (350 / 500) | ❌ | ✅ | ✅ | ✅ | ✅ | – |
| M10a | Maplewood, Level 10 just reached | 10 (0 / 1400) | 8 (470 / 500) | ❌ | ✅ | ✅ | ✅ | ✅ | – |
| M10b | Level 10, 700 of the 1,400 to Westbridge | 10 (700 / 1400) | 9 (670 / 750) | ❌ | ✅ | ✅ | ✅ | ✅ | – |
| M10c | Level 10, 1 XP short of Level 11 | 10 (1399 / 1400) | 10 (619 / 1500) | ✅ | ✅ | ✅ | ✅ | ✅ | – |
| J11a | Like Julie's: Level 11 just reached, 600 XP banked aside by the Westbridge update | 11 (0 / 3000) | 10 (620 / 1500) | ❌ | ✅ | ✅ | ✅ | ✅ | – |
| J11b | Like Julie's: Level 11, 1,200 of 3,000, 300 banked aside, 9 Westbridge jobs done | 11 (1200 / 3000) | 11 (320 / 3000) | ✅ | ✅ | ✅ | ✅ | ✅ | – |
| J11c | Level 11, 1 XP short of Level 12 | 11 (2999 / 3000) | 11 (2119 / 3000) | ✅ | ✅ | ✅ | ✅ | ✅ | – |
| L12 | Level 12 (the top), 800 past its start | 12 (800 / 0) | 11 (2920 / 3000) | ❌ | ✅ | ✅ | ✅ | ✅ | – |
| V5a | Version 5 save (never opened since Westbridge): 3,345 XP, Level 10 with 2,000 past its start | 11 (0 / 3000) | 10 (620 / 1500) | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ |
| V5b | Version 5 save at Level 8 (900 XP) | 8 (65 / 240) | 8 (25 / 500) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

**A new player** (Template at 6): Level 1, 0 XP, 25 to the next: ✅.

**C7, the attributes:** the server's worst case is 444 bytes of 1024 (budget 896); the level attributes are all in the budget list: ✅.

**72 of 79 checks pass.**
