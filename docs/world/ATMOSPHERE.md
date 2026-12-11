# Environmental atmosphere (Milestone 4E)

Built 2026-12-10. Maplewood now sounds like a small town, and the park moves: water pours over
the fountain's bowls, the lawn grass bends in a light breeze, the trees nearby sway a little, and
butterflies flutter over the flower beds. Everything here runs on each player's own screen; the
server does nothing new, and no job, pay, XP or customer rule changes. The lighting is unchanged
(day and night was deferred as a future enhancement: UPGRADE_BACKLOG.md, "Day and night").

Screenshots: `captures/atmosphere/` (not committed).

Settings: `src/shared/Config/Ambience.luau` (sound) and `src/shared/Config/Scenery.luau`
(movement). Code: `AmbienceController`, `Footsteps`, `SceneryController` and `Trees` in
`src/client/Controllers`.

## Sound

All recordings are free Creator Store sounds, most from Pro Sound Effects (a verified creator),
played with Roblox's newer audio objects (audio players, emitters and wires), like the traffic.

| Layer | What you hear | Where |
|---|---|---|
| Town | A calm small town: birds, a dog far off, a car going by now and then, distant yard work (62 s loop) | Everywhere outdoors |
| Wind | Leaves rustling in the wind (76 s) | Quiet in the streets, about twice as loud in the park |
| Fountain | Water falling steadily (38 s) | From the fountain itself: full within about 7 studs, fading out by 55 |
| Birds | A few seconds of birdsong from a tree near you, every 22 to 50 seconds | Outdoors only; a random tree 12 to 38 studs away |
| Rooms | Maple Market: shoppers and trolleys. Spoke & Pedal and Threads: a calm room with the air on. Community Center: a big airy hall. Homes and the apartment: the same calm room, softer | Inside each building |
| Footsteps | Grass, pavement, wooden floors, and the grocery's hard floor | Under every player's character |

- **Moving between places:** levels glide rather than switch (about half a second). Stepping
  inside a building fades in its room sound and turns the outdoor sound down to about a third,
  muffled as if heard through the walls. Stepping out reverses it.
- **Variety:** each loop starts from a random point whenever it starts. The birds use two
  recordings, a random stretch of a few seconds each time, at a slightly different speed, from a
  different tree.
- **Kept clear:** while the phone rings, or for a moment after the cash sound, all of it drops to
  about a third, so the ringtone and the cash sound stand out. The work sounds (mower, blower,
  vacuum, hose and so on) are far louder than any of these layers. Both were checked in a
  playtest: ringing a mowing job dropped the town sound from 0.90 to 0.31, and it came back when
  the call was answered; finishing the job did the same for the cash sound.
- **Rooms** are found when the game starts: every model named `Interior` (each shop, the
  Community Center's three parts and each house) plus the apartment's two units. The building
  each belongs to picks its sound; anything not listed is a home.
- **Footsteps:** Roblox plays a walking loop for each character. Whenever the ground under a
  character changes, its recording, speed and volume are swapped for that ground, and a pitch
  shift puts it back at a natural pitch after it is sped up to walking pace. Grass, mud and sand
  sound like grass; concrete, pavement, asphalt, brick and stone like pavement; wooden floors like
  wood; marble and tile like a hard floor. Anything else (plastic benches, the gazebo) keeps
  Roblox's own footsteps. Residents and pedestrians have no footsteps yet (see the backlog).

The old birdsong (a few seconds every one to two minutes, from nowhere in particular) is replaced
by the birds above.

## Movement

### The fountain

Water pours over the rim of each bowl: 14 thin streams from the top bowl into the middle one, 26
from the middle bowl into the pool. Each stream is a beam with a moving white streak, so the water
looks like it is falling, with a few drops tumbling off the rims and rings spreading on the water
where it lands. The positions come from the fountain model (top rim 1.68 studs out at height 8.1,
middle rim 3.5 out at 5.38, pool surface at 1.68). The existing spray at the top and the mist
stay as they were. It is only drawn within 160 studs. Cost: 40 beams and 4 small particle
emitters, about 100 particles alive at once.

### Grass and trees

- **A light breeze** (3 studs per second, from the west) blows over the whole world. The grass the
  game grows on the lawns bends and ripples with it, and the clouds drift. This costs nothing per
  plant.
- **Trees sway** only near you: the nearest 18 trees within 70 studs (at most 3,000 parts) lean a
  little downwind, at most about half a degree, swaying slowly with a quicker flutter on top, all
  moved by the same wind. Gusts travel through them in the direction of the wind, each tree a
  little out of step. They lean from the ground, so roots stay put, and the trunk collider never
  moves, so nothing about walking or jobs changes. Trees that drop out of range are put back
  exactly where they were. Measured in a playtest: 13 trees (632 parts) take about 0.24 ms per
  update, 15 updates a second.

### Butterflies

Seven monarch butterflies over six of the park's flower beds (two at one of them). Each flutters
about over its bed on a wandering line, wings beating about 7 times a second, and now and then
settles on a flower for a few seconds, slowly opening and closing its wings. Only butterflies
within 80 studs are shown and moved. The butterfly is an AI-generated model (left wing, right
wing and body as separate pieces, so the wings can beat), stored in the place at
`ReplicatedStorage.Scenery.Butterfly`.

## Checks

- Tests: config checks for the sound layers, rooms, footsteps, fountain geometry, tree sway and
  butterflies (91 tests pass).
- Playtest: every layer loads and plays; each shop, the Community Center and the apartment play
  their room sound with the outdoors muffled; footsteps switch on marble, wood, grass and pavement;
  the ringtone and cash sound dip the ambience; a mowing job was rung, accepted and finished
  normally; no errors from any of it.
- I can't listen to the result, so the volumes are set from each recording's measured loudness.
  Please check them by ear; every level is one number in `Config/Ambience.luau`.
