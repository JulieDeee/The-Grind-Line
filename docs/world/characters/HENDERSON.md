# Mrs. Henderson: the first resident (Milestone 4A prototype)

Customer id `Henderson` (`Config/NPCs.luau`), 16 Oak Ln, a Cape Cod. Approved portrait:
`customers/` (unchanged). Built to `docs/world/CHARACTER_STANDARD.md`.

Status: prototype, waiting for approval. The other 15 customers are not started.

## Where everything is

| What | Where |
|---|---|
| Body (chosen) | `ReplicatedStorage.Residents.Henderson`, attribute `NpcId = "Henderson"` |
| Earlier tries and spare parts | `ServerStorage.ResidentDrafts` (not used by the game) |
| Routine, walk settings, safe spots | `src/shared/Config/Residents.luau` |
| Routine math | `src/shared/Util/Routine.luau` |
| Plans her day (server) | `src/server/Services/ResidentService.luau` |
| Draws and animates her (each player) | `src/client/Controllers/ResidentController.luau` |
| Screenshots and recordings | `captures/henderson/` (local only, not in git) |

## Approved look

From the portrait: soft wavy silver-gray short hair, fair skin, kind blue eyes, a gentle smile, thin
round glasses, a lavender cardigan over a cream lace blouse. Approved for the parts the portrait
doesn't show: a mid-calf heather-gray skirt, skin-tone tights and brown walking shoes.

## Generation

All three tries used `generate_avatar` with pipeline `npc`, static head, standard R15 (not R15+),
async.

**Try 1** ("Mrs Henderson", kept as `Henderson try 1`):

> A kind, friendly elderly woman about 68 years old, premium stylized realism in the style of a
> modern 3D animated film, natural adult human proportions, average height, slightly soft build.
> Soft voluminous wavy silver-gray hair in a short layered bob swept back from the face, with gentle
> curls framing the cheeks and covering the tops of the ears. Warm rosy fair skin with light smile
> lines, kind blue eyes, softly arched gray eyebrows, a warm closed-mouth smile. Thin round gold
> wire-rimmed glasses. She wears a soft lavender cable-knit long-sleeved cardigan, open at the front,
> over a cream lace blouse with a scalloped V neckline and small cream buttons. A mid-calf
> heather-gray A-line skirt, skin-tone tights, and low brown leather walking shoes.

Result: 50,152 triangles. The cardigan came out pink and the head too large (cartoon proportions).

**Try 2** ("Mrs Henderson B", two results, kept as `Henderson try 2` and `... second result`):
the same description plus "about seven and a half heads tall" and "pale lavender (soft light
purple-gray, not pink)". Result: still pink, and a purple skirt. 49,608 and 49,426 triangles.
Recoloring the textures in Studio worked on screen but can't be saved: Studio can't yet publish an
edited image, and the other ways out (Open Cloud download, a local server) are blocked by
permissions we agreed not to change.

**Try 3, chosen** ("Mrs Henderson C"):

> A kind elderly woman about 68 years old with realistic adult human proportions: about seven and a
> half heads tall, a normal-sized head, average height and a slightly soft build. Premium stylized
> realism, like a high-quality modern 3D animated film, not chibi, not cartoonish. Soft voluminous
> wavy silver-gray hair, short layered, with gentle curls over the ears. Fair, pale, lightly rosy
> skin with fine smile lines, kind blue eyes, a gentle closed-mouth smile. Thin round gold
> wire-rimmed eyeglasses on her face. A light purple lilac cardigan, the cool blue-violet color of
> lilac flowers, definitely purple and not pink or rose, long sleeves, open at the front, over a
> cream lace blouse with a V neckline. A mid-calf A-line skirt in plain neutral medium gray, like
> gray heather wool, with no purple or blue tint. Skin-tone tights and low brown leather walking
> shoes.

Result: lavender cardigan, cream blouse, mid-calf skirt, skin-tone legs, brown lace-up shoes. Size
4.21 x 6.04 x 1.59 studs, head 1.35 studs tall (about 4.5 heads), hip height 2.07. No glasses (added
below).

Differences from the approved look, for review:

- The skirt is darker than heather gray, closer to charcoal.
- Her skin is a little warmer and tanner than the portrait's.
- The generator didn't add the glasses.

## Glasses

A `Glasses` model inside her body, built from 38 small parts rather than a generated mesh (the
generated glasses, asset 101266481285671, had solid lenses; kept as a spare in drafts):

- Two round rims of 16 thin segments each (wire 0.02, radius 0.155, 0.07 gap at the bridge), color
  RGB 140, 108, 84 (the portrait's thin dark-bronze rims), SmoothPlastic, reflectance 0.1.
- Two clear lenses (Glass, transparency 0.9), a bridge, two arms 0.6 long, and an invisible center.
- Placed at `Head.CFrame * CFrame.new(0, -0.065, -0.625)` (the face depth was measured with a ray).
  Each part is welded to the head, unanchored, and can't collide, be clicked or be touched.

## Rig

- Standard R15 with Roblox's new joints (AnimationConstraints).
- **Arm fix:** the generator delivered her in an A-pose, arms 45 degrees out. Roblox animations
  expect arms hanging down, so every pose held her arms out. Each arm (upper arm, lower arm, hand)
  was turned down about the shoulder joint so it points 0.06 out, 1.0 down, 0.03 back, and the
  shoulder, elbow and wrist joint frames were squared to the world. No gaps at any joint. The
  untouched body is kept as `Henderson try 3 as generated (A-pose arms)`.

## Assets and ownership

60 assets from the chosen try (15 meshes plus color, roughness and metalness maps; no normal maps)
and every generated animation are owned by the experience's owner (tragic_alec, user 2375407798),
checked with `MarketplaceService:GetProductInfo` against `game.CreatorId`. The walk is Roblox's own
default R15 walk (507777826), which any experience may play.

Body meshes:

| Part | Mesh id | Triangles |
|---|---|---|
| Head | 114918152117544 | 8,411 |
| UpperTorso | 103755735443395 | 10,670 |
| LowerTorso | 128516133196629 | 5,775 |
| LeftUpperArm | 121215845008504 | 1,034 |
| RightUpperArm | 84159912406728 | 1,095 |
| LeftLowerArm | 87988089152885 | 954 |
| RightLowerArm | 83151327302659 | 892 |
| LeftHand | 87168898279741 | 1,245 |
| RightHand | 96422087948615 | 1,311 |
| LeftUpperLeg | 128785826272230 | 4,298 |
| RightUpperLeg | 113020206325153 | 5,035 |
| LeftLowerLeg | 119238434739955 | 1,979 |
| RightLowerLeg | 111440402784013 | 1,759 |
| LeftFoot | 109095190483440 | 1,968 |
| RightFoot | 111785280874182 | 1,930 |
| **Total** | | **48,356** |

Head color map: 89004189305824. The glasses add 38 simple parts.

## Complexity against the 10,000-triangle target

She is about 4.8 times the target, and each of her 15 parts has its own 1024 texture set. The
generator can't be asked for fewer triangles. What keeps it workable now:

- Each player only draws residents within 160 studs of the camera, and Roblox lowers mesh detail
  with distance on its own.
- She has no physics, collisions or touch, and is moved by one anchored root.

Options to reach the target, for a decision before the other 15:

1. Reduce each mesh (keeping its texture layout) outside Studio and upload the lighter meshes to
   the same account. The most reduction, about an hour per character, needs an import step.
2. Accept about 48k for the 16 customers, since only a few are ever drawn at once, and measure
   phone frame times in 4G.
3. Wait for the generator to offer a lower-detail option.

## Animations

| Name | Asset id | Prompt |
|---|---|---|
| Walk | 507777826 | Roblox's default R15 walk (see below) |
| Idle | 75408011142073 | "an elderly woman stands in place relaxed, arms hanging naturally down at her sides close to her body, breathes softly, shifts her weight gently from one foot to the other, small natural head movements, a calm seamless idle loop that ends in the same pose it started" |
| Tend | 119012900387769 | "...bends forward slowly at the hips with slightly bent knees, and tends low flowers... stays in place" |
| Mail | 131419049457166 | "...reaches forward with her right hand at chest height to open a small mailbox lid, takes out a few letters..." |
| Look | 96723954034422 | "...looks around slowly and contentedly, turning her head to the left, then to the right, briefly raising her right hand to shade her eyes..." |

Their editable clips are in `ServerStorage.RBX_ASSISTANT_ANIMGEN`.

**Walk settings** (`Config/Residents.luau`):

- `walkSpeed = 3.6` studs a second, about 1 m/s.
- `walkWeight = 0.6`: the walk shows at 60% over her standing pose, for shorter, gentler steps
  (foot lift 0.8 studs instead of 2) and calmer arms.
- `walkAnimationPace = 4.9`: measured on her body at that weight, the feet don't slide at 4.9 studs
  a second, so at 3.6 it plays at 0.73 speed.
- `walkUpright = 10` degrees: the default walk leans about 14 degrees more than she stands. The
  controller straightens her waist by 10 degrees (times the walk's weight) after each animation
  step, keeping a slight lean.
- Fades of 0.35 s between poses. Walk plays at Movement priority, the rest at Idle.

**Why not a generated walk:** four were generated (102537710584575, 105400125410754,
112950783400728, 99707819144012). All took tiny steps (about 0.5 to 0.75 studs a second when
measured) or slid their feet at any speed, and all moved the hips forward over the loop and snapped
back. The controller now removes any sideways and forward hip movement an animation adds, so she
stays exactly on her route.

**First idle** (110100839952422) held her hands forward at the waist, which looked stiff once her
arms rested correctly; replaced by the idle above.

## Routine

Her day is a chain of activities chosen at random with weights, never the same one twice in a row,
each for a random length: tending the roses and the east bed, standing on the porch, checking the
mailbox, looking over the garden from the lawn, a turn around the back yard, and standing at the end
of the walk watching the street. Longer walks sometimes stop partway for
2-4 s to look around. She walks only along her paths (front walk, sidewalk, side yard), never
through beds or the house.

**When her property has an accepted job:** she finishes the step she's on, then walks to a safe
spot and waits there, in short moments (since 2026-12-10): watching the player work, at ease,
looking around, or a small step (see "Waiting during a job" in [CUSTOMERS.md](CUSTOMERS.md)):

- Garden, window and grocery jobs: on the lawn west of the front walk (`GardenView`), facing the
  porch. Moved off the walk itself after the first recording showed her standing on the path to the
  job.
- Leaf blowing: by the driveway corner (`SideFront`).

When the job ends she walks back into her routine. She never vanishes or teleports.

## Tested

- Gardening job (played in Studio): ring Mrs. Henderson's garden call, accept. She was tending the
  east bed, walked to the lawn in about 12 s, and waited. After the job finished she walked to the
  roses and carried on. No errors.
- Her feet: idle within 0.1 stud of the ground; walking within about 0.1 on average.
- Her hips stay within 0.1 stud of her planned route while walking.

## Screenshots and recordings (`captures/henderson/`)

1. `1-front.jpg`, `2-side.jpg`, `3-back.jpg`: in the park, idle.
2. `4-outside-her-house.jpg`: on her front walk.
3. `5-beside-standard-avatar.jpg`: beside a default Roblox avatar.
4. `henderson-idle.mp4`: on her porch.
5. `henderson-walk.mp4`: walking out to the sidewalk.
6. `henderson-gardening-job.mp4`: the job demo above.

## Ready for later

`ResidentService.where("Henderson")` and `ResidentService.activity("Henderson")` say where she is
and what she's doing, for greetings, conversations, recognizing players and referrals later.
