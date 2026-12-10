# Character standard: residents and customers

How every resident body in The Grind Line is made, in every district, so they all look like they
belong to the same world. Mrs. Henderson (`docs/world/characters/HENDERSON.md`) is the first one and
the worked example.

## The look

- **Style:** premium stylized realism, like a modern 3D animated film. Not chibi, not blocky, not
  a player avatar.
- **Proportions:** natural adult proportions, about seven and a half heads tall. The head should be
  about a quarter of the body's height or less (Mrs. Henderson: head 1.35 of 6.04 studs).
- **Height:** about the same as a standard player avatar (about 6 studs with hair). Adults vary a
  little; children and very tall people are the exception, not the rule.
- **The portrait comes first.** Each customer's approved portrait in `customers/` is the reference
  for the face, hair, skin, glasses and upper clothing. Anything the portrait doesn't show (usually
  below the waist) is proposed in writing and approved before generating.
- **Colors match the portrait.** Check the generated colors against it. The generator drifts
  (pale lavender came out pink twice), so name colors plainly ("light purple, the color of lilac
  flowers, not pink") and say what they must not be.
- **Small details** the generator misses (thin glasses, jewelry) are added as a few small parts
  welded to the head. Generated meshes fill in thin shapes (generated glasses came with solid
  lenses), so thin wire shapes are built from parts: see Mrs. Henderson's glasses.
- **Colors can't be fixed afterwards.** Edited textures can't be saved from Studio yet, so a wrong
  color means generating again with plainer color words.

## How a character is made

1. **Write the description** from the portrait using the template below.
2. **Generate** with `generate_avatar`: pipeline `npc` (clothing baked into one body), static head
   (`dynamicHead` false), standard R15 (`r15Plus` false), `async` true. Never start a playtest while
   a generation runs: the job loses Studio and fails. **Run two at a time:** the generator refuses
   a third ("submit job failed" or "INTERNAL_ERROR"), so start the next one as each finishes. Each
   takes about 20 minutes; the odd one fails on the generator's side and simply needs a retry.
3. **Check** it in Edit mode beside the portrait and a standard player avatar: face, hair, skin,
   colors, proportions, height. Measure the triangles (see "Budget"). If it isn't close, adjust the
   description and generate again. Keep each try in the doc, with what changed.
4. **Add missing details** (glasses) as a welded accessory part. The generator left glasses off
   every customer whose portrait has them, so they are built from thin parts: lens centers at eye
   height, the front just ahead of the nose bridge (found by casting a ray at the face), arms back
   to the ears. Eye height differs from face to face (Mrs. Morgan's eyes sit 0.15 below the
   `FaceFrontAttachment`, Mr. Brooks's level with it), so check a close-up and adjust.
5. **Put the chosen model** in `ReplicatedStorage.Residents.<CustomerId>` with the attribute
   `NpcId` set to the customer id from `Config/NPCs.luau`. Delete the unused tries from Workspace.
6. **Animations** (see below), then add the resident to `Config/Residents.luau`.
7. **Document it** in `docs/world/characters/<NAME>.md`: every prompt tried, asset ids, sizes,
   triangles, animation ids and settings, and the screenshots.
8. **Approval:** screenshots from the front, side and back, outside the home, and beside a player
   avatar, plus idle and walk recordings.

### Description template

```
A <kind/brisk/...> <man/woman> about <age> years old with realistic adult human proportions:
about seven and a half heads tall, a normal-sized head, <height> and a <build> build.
Premium stylized realism, like a high-quality modern 3D animated film, not chibi, not cartoonish.
<Hair: color, length, style>. <Skin tone and age details>, <eye color>, <expression>.
<Glasses or other face details>.
<Top: garment, plain color name and what it must not be, fabric>, over <under-layer>.
<Bottom: garment, length, plain color, "with no ... tint">. <Legs>. <Shoes>.
```

## Rig and body setup

- Standard R15 from the generator, with Roblox's new joints (AnimationConstraints). Our code only
  plays animations and nudges a joint's `Transform` (the walk's upright fix), which works on both
  the old and new joints.
- **Check the arms.** The generator can deliver the body in an A-pose (arms 45 degrees out).
  Roblox animations expect arms hanging down, so every pose then holds the arms out. Fix it once in
  Edit: turn each arm (upper arm, lower arm, hand) down about its shoulder joint, then square the
  shoulder, elbow and wrist joint frames to the world. **Anchor every part and disable the joints
  first**, then place each part from its parent joint (root outward), and re-enable them: in Edit
  mode, moving one part of a jointed body drags the whole body with it and scrambles the pose.
  Keep the untouched body in `ServerStorage.ResidentDrafts`.
- The body is drawn on each player's screen by `ResidentController`, cloned from
  `ReplicatedStorage.Residents`. Every part: `CanCollide`, `CanQuery`, `CanTouch` false,
  `Massless` true. The root is anchored and moved by the controller. The Humanoid's state machine is
  off and its name and health bar are hidden.
- Residents never block players, doors, tools or job spots, and can't be clicked or hit.

## Animations

- Every character needs **Walk** and **Idle**. The walk is Roblox's default (below); the rest are
  made per character with `generate_animation` (in Edit mode, not during a playtest) and published
  to the owner's account. Activities add their own (Mrs. Henderson: Tend,
  Mail, Look).
- Prompts describe the person's age and manner, say "stays in place" for anything but the walk, and
  ask for a loop that "ends in the same pose it started".
- Walk plays at Movement priority, everything else at Idle priority, all looped, with a 0.35 s
  blend between them.
- **Walking speed** is set per resident (`walkSpeed`, studs per second; players walk at 16). The
  walk animation's natural pace is `walkAnimationPace`; the animation plays at
  `walkSpeed / walkAnimationPace` so feet don't slide. Older residents walk at 3.4 to 3.8 studs a
  second (3.8 for long legs like Mrs. Grant's, so her steps don't drag); adults at 5 (about
  1.4 m/s).
- **The walk:** the generator's walks take steps far too short and slide their feet, so residents
  use Roblox's default R15 walk (507777826, free for any game), tuned per person:
  - `walkWeight` (0-1) shows the walk over the standing pose, for shorter, calmer steps (0.6 for an
    older person; 1 for a brisk adult).
  - `walkUpright` (degrees) straightens the back if the walk leans more than suits them.
  - Measure `walkAnimationPace` on the body at that weight: the speed at which a planted foot
    stays still. In Edit: play Idle and the walk (at its weight) on a clone, step the Animator with
    `StepAnimations`, follow the feet through the joints (`Attachment0 * Transform *
    Attachment1:Inverse()`), and take the median backward speed of the lower foot. That method reads
    15% high against Mrs. Henderson's measured 4.9, so multiply by 0.867. Legs differ, so measure
    every body.
- Some animations move the hips forward over the loop and snap back. The controller removes that
  movement, so the body always stays on its route.
- Check the idle on the fixed body: the arms should hang relaxed, not held in front.

## Routines

Written in `Config/Residents.luau` per resident:

- **Nodes:** named points on their property and the nearby sidewalk. **Links:** which nodes they
  can walk straight between. Walks follow links only (shortest way), so they keep to paths and
  never cut through houses or beds.
- **Activities:** where, what pose, how long (a random range), how often (weight), and which way
  they face. The same activity never repeats twice in a row, holds are random lengths, and some
  walks pause partway to look around, so the routine doesn't read as a loop.
- **Safe spots:** where they go while a player has an active job at their property, by job type,
  with a default. They walk there; they never vanish or teleport. Keep safe spots off the path the
  player takes to the job (not on the front walk).
- **Check the routes in the world:** every spot must have room to stand (nothing solid within
  0.7 studs, up to head height) and every link a clear straight walk (a body-sized box cast along
  it). Low tree branches, fountain rims, door frames and bike racks all caught routes on the first
  pass. Several residents sharing a front (the apartment) each get their own spots.

## Budget

- **Target:** about 10,000 triangles and one texture set per character, for phones.
- **What the generator makes today:** about 49,000 to 50,000 triangles across 15 parts, each part
  with its own 1024 texture. This is over the target; see the resident's doc for the measured
  numbers and the plan.
- Each screen draws only the nearest residents: within 160 studs and 16 at most, stepping down to
  110 and 10, then 80 and 6, while its frames run slow (median frame time over 3 s above 1/30 s),
  and back up when they're quick (below 1/45 s). At most one body is built or brought back per
  frame; a body that goes out of range is kept for 2 minutes and reused. Beyond 60 studs a resident
  updates 20 times a second, beyond 110 ten times, and a far resident who is standing holds still.
  Positions always come from the server's plan and clock, so every player sees the same thing.
- Texture memory: one unique body adds 1 to 3 MB at a time (measured with Mr. Alvarez; Roblox
  streams lower texture levels for small or distant bodies), so 16 unique bodies stay under about
  50 MB.
- Measure triangles in Edit mode with `AssetService:CreateEditableMeshAsync` on each MeshPart's
  `MeshId` and count `GetFaces()`.

## Ownership

Every generated asset (body meshes, textures, accessories, animations) must be owned by the
account that owns the experience, so the published game can load it. Check with
`MarketplaceService:GetProductInfo(id).Creator` against `game.CreatorId`, and record the result.
No other creators' assets, no paid assets.

## Ready for later

The resident record is keyed by the existing customer id, and `ResidentService.where(npcId)` and
`ResidentService.activity(npcId)` say where someone is and what they're doing at any moment.
Greetings, conversations, recognizing returning players and referrals build on those without
changing the body or routine.
