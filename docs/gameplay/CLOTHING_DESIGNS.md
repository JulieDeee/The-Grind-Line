# Threads: the clothing catalog

Status:
- **Catalog approved** (2026-12-12): 15 pieces to buy, $1,125, plus the free Maplewood Professional
  Cap at level 10.
- **All 15 pieces made and on sale** (Phase 7.3, 2026-12-12). The three samples were approved
  first; the other 12 follow the approved designs, prices, colors and levels.
- **The Maplewood Professional Cap is given** (Phase 7.5, 2026-12-12): once, free, when a player
  reaches level 10, and to players already there on their next visit (`Lifestyle.GRANTS_ON` is
  on). It goes into the Wardrobe and is never put on for the player. It is never sold.
- **"Hide my hair under hats"** is in the Wardrobe (off by default).

Everything below is configurable in `Config/Lifestyle` (the `CLOTHING` table): names, levels,
prices and designs.

## Rules for every piece

- **Your avatar stays yours.** Pieces are worn over your own avatar. Your face, skin and body are
  never changed, and nothing of your own is ever deleted or replaced for good. While a Threads
  piece covers a slot, your own item in that slot is hidden; it comes back as soon as the piece
  comes off.
- **"My own avatar"** (in the Wardrobe) takes off everything from Threads in one tap and restores
  exactly what you had, hair included.
- **Cosmetic only:** no pay, XP, skill XP, reputation, Fitness, speed or star effect. That includes
  the running shoes.
- **Owned for good once bought.** Cash only, with a Bank line. No Robux pieces in Milestone 7.
- **Original designs made for the game.** No real brands. The only logos are Maplewood's own
  (Hartwell, Threads, Maplewood).
- **Everyone sees what you wear.** The server dresses your character.
- **The pieces never touch anything.** No collision, touch or query, and no weight. Movement,
  bikes, swimming and tools are unaffected.

## The catalog

| Piece | Group | Slot | Kind | Level | Price | Design | State |
|---|---|---|---|---|---|---|---|
| Baseball Cap | Headwear | Head | 3D | 2 | $25 | Navy six-panel cotton cap, curved brim | On sale |
| Sunglasses | Eyewear | Face | 3D | 2 | $30 | Tortoiseshell frames, smoked lenses | On sale |
| Classic T-Shirt | Tops | Shirt | flat | 2 | $35 | Cream crew-neck tee | On sale |
| Everyday Runners | Footwear | Feet | 3D | 2 | $45 | White with navy accents | On sale |
| Hi-Vis Work Vest | Workwear | Vest | 3D | 3 | $40 | Fluorescent yellow, silver reflective bands, over your top | On sale |
| Canvas Backpack | Back | Back | 3D | 4 | $50 | Waxed olive canvas, leather straps, brass buckles | On sale |
| Hartwell Work Shirt | Workwear | Shirt | flat | 4 | $60 | **Burgundy**, two chest pockets, stitched Hartwell patch | On sale |
| Knit Beanie | Headwear | Head | 3D | 5 | $35 | Rib-knit charcoal, turned-up cuff | On sale |
| Casual Hoodie | Tops | Shirt | flat | 5 | $75 | Dusty sage fleece | On sale |
| Performance Runners | Footwear | Feet | 3D | 5 | $85 | Charcoal with orange accents | On sale |
| Denim Jacket | Outerwear | Shirt | flat | 6 | $90 | Mid-blue trucker jacket, copper buttons, flap pockets, over a white tee | On sale |
| Classic Denim Jeans | Bottoms | Pants | flat | 6 | $85 | Medium-blue straight-leg | On sale |
| Wristwatch | Wrist | Wrist | 3D | 8 | $120 | Steel field watch, cream dial, brown leather strap | On sale |
| Leather Jacket | Outerwear | Shirt | flat | 10 | $200 | Dark brown, zip front, snap collar | On sale |
| Maplewood Elite Runners | Footwear | Feet | 3D | 10 | $150 | Forest green and white, subtle gold | On sale |
| Maplewood Professional Cap | Headwear | Head | 3D | 10 | given | Forest green, gold maple leaf | Given at level 10 (Phase 7.5) |

**15 pieces to buy: $1,125.** Ten are Clothing purchases in the Bank, five are Accessory
purchases (cap, sunglasses, backpack, beanie, watch).

The Maplewood Professional Cap:
- is given once, automatically, when a player reaches level 10, including players who are
  already there, with the Maplewood Professional milestone card (Phase 7.5). The server gives it,
  so respawning, rejoining or reaching level 10 again never gives a second one;
- costs nothing (no Bank purchase) and gives no bonus of any kind;
- waits in the Wardrobe, "In your wardrobe", until the player chooses to wear it (tested: Wear and
  Remove, 2026-12-12);
- is never sold and never listed in Shopping. Trying to buy it is refused with "Given free at
  level 10, never sold";
- is not on the level-up card's "AT THREADS" list.

**Running shoes:** all three pairs are cosmetic only and have no effect on speed, Fitness or the
Running Club. Each is one `Feet` piece, so future athletic collections can add more without new
code. None are planned in Milestone 7.

## Groups and slots

The Wardrobe shows these groups, in this order:
1. Headwear
2. Eyewear
3. Tops
4. Outerwear
5. Bottoms
6. Footwear
7. Back
8. Wrist
9. Workwear

New groups can be added to `Lifestyle.WARDROBE_GROUPS`.

**One piece per slot.** Wearing a second piece in the same slot replaces the first, and the
Wardrobe says "Replaces your …" before you tap. The slots are:
- **Head:** caps, beanies.
- **Face:** sunglasses.
- **Shirt:** T-shirts, hoodies, jackets and the work shirt (all flat art).
- **Vest:** the hi-vis vest.
- **Pants:** jeans.
- **Feet:** the runners.
- **Back:** the backpack.
- **Wrist:** the watch.

So a jacket and a T-shirt can't be worn together (see the limits below), but a hat, sunglasses, a
top or jacket, the vest, jeans, runners, a backpack and a watch can all be worn at once (eight
slots).

## Hide my hair under hats

A switch in the Wardrobe, below "My own avatar":
- **Off by default.** Each player chooses; the choice is saved (`Wardrobe.HideHair`) and comes back
  after respawning and rejoining.
- **On:** while a Threads cap or beanie is worn, the player's own hair accessories are hidden, so
  big hair or a built-in hat no longer swallows the hat.
- Hair is only hidden, never removed: it comes back as soon as the hat comes off, on "My own
  avatar", and whenever the switch is turned off. With no hat on, the switch changes nothing.

## How each kind is worn

- **3D pieces (caps, beanie, sunglasses, vest, backpack, watch, runners):**
  - Made with Studio's mesh generator, realistic like the furniture.
  - Each is sized to the body that wears it:
    - caps 1.1 × the head's width, the beanie 1.12;
    - sunglasses 0.98 × the head's width, in front of the face;
    - the vest 1.1 × the torso's width, down over the hips;
    - the backpack 0.62 × the torso's width, on the back;
    - the watch round the left wrist (left lower arm; on R6, the bottom of the left arm);
    - each shoe 1.12 × the foot.
  - Each is held by the body's own attachment (hat, face, body front, body back, left wrist, feet),
    the way Roblox attaches every accessory, so it follows the body at any size and through every
    animation.
- **Flat pieces (tee, work shirt, hoodie, both jackets, jeans):**
  - Drawn on Roblox's classic shirt or pants template, in code (C# through PowerShell).
  - Each replaces your shirt or pants only while worn.

## Production standards (Department 07, adopted 2026-12-18 in F07.4)

The F07.3 mesh budgets are Department 07's standard for every new 3D clothing piece. The 140-piece
benchmark below is the reference that new pieces are measured against.

**Triangle budget per piece:**

| Kind | Budget | The F07.3 pieces |
|---|---:|---|
| Watch and other small wrist pieces | 1,000 | Wristwatch 984 |
| Glasses and face pieces | 1,500 | Sunglasses 1,476 |
| Headwear | 2,500 | Baseball Cap 2,452, Professional Cap 2,474, Knit Beanie 2,466 |
| Shoes (per shoe; a pair is worn) | 2,500 | Everyday 2,454, Performance 2,450, Elite 2,466 |
| Vests and backpacks | 3,000 | Hi-Vis Vest 2,970, Canvas Backpack 2,926 |

A full 3D outfit of a cap, glasses, vest, backpack, watch and two shoes stays under 16,000 triangles
(15,716 with the F07.3 pieces; it was 46,736).

**Making a piece:**
1. **Reduce the mesh to its budget without regenerating the design.**
   - Use the method in [tools/f073_reduce_meshes.py](../../tools/f073_reduce_meshes.py): merge
     seam-split vertices, collapse to just under the budget, keep the UVs and project the original's
     shading normals.
   - Check the shape drift and that the texture still lands where it should. The piece keeps its
     existing texture.
2. **Convert to GLB** with [tools/f073_obj_to_glb.py](../../tools/f073_obj_to_glb.py).
   - It turns the mesh half round, because Roblox's glTF importer takes +Z as the front. An unturned
     file arrives facing backwards.
3. **Upload as a Model asset** and wait for moderation to approve it.
4. **Check the uploaded mesh against the original** before using it: size within 0.5%, the same
   facing, the same texture.
5. **Use it in `Config/Props`** with the old mesh id kept in a "-- was" comment for rollback.
   - Add its entry to `ServerStorage.PropMeshCache` (`rbxassetid://<mesh>|Box`, from
     CreateMeshPartAsync with Box collision, anchored at the origin). Keep the old entry.
6. **Check the fit in Play** on several bodies: head pieces facing forward, the backpack flap out,
   the shoes pointing forward.
7. **Run the benchmark below** and compare it with the reference.

**Loading:** clothing loads by priority (`Util/ClothingPlan`, `ClothingLoader`).
- While the whole catalog's content fits `ClothingPlan.JOIN_BUDGET` (60 pictures, meshes and
  textures; 26 today), all of it loads at join.
- Past that, a player loads their own outfit first. Their owned pieces follow in the background,
  four at a time, and only while the game's own download queue is quiet.
- Other players' outfits and anything opened in Shopping load when needed.
- Every new piece counts toward the 60. Past it, the priority order takes over by itself, so no
  change is needed.

**Benchmark reference** (Studio, 2026-12-18; full notes in `captures/f07_3/perf/README.md`):
- **The scene:**
  - 20 default R15 bodies, anchored in 4 rows of 5, 4 studs apart, at y 1003, turned to face +Z.
  - Each wears seven pieces, 140 in all: a head piece (cap, beanie and professional cap in turn),
    the sunglasses, the vest, the backpack, the watch, and two shoes (the three runners in turn).
  - The pieces are put on with `Dresser.dress` and the live templates.
  - Screens are hidden. The camera is fixed at `CFrame.lookAt((0, 994, 24), (0, 1004, -6))`, FOV 70.
- **The measurement:** settle 3 s, then average Stats over 5 s.
- **Compare in one session.** Alternate the old and new sets on the same bodies, because Studio's
  frame time changes from session to session. Undressed, the scene is 108,964 triangles and 69 draw
  calls.

| | Original meshes | F07.3 meshes (reference) |
|---|---:|---:|
| Scene triangles | 1,061,678 | 423,602 |
| The clothing's own triangles | 952,714 | 314,638 |
| Shadow triangles | 0.75 to 1.23 million | 0.23 to 0.40 million |
| Draw calls | 189 | 189 |
| Frame time (average of 3) | 52.8 ms | 39.6 ms |
| FPS (average of 3) | 19.0 | 25.4 |

## Assets

| Piece | Kind | Asset |
|---|---|---|
| Baseball Cap | 3D | mesh 125247689989336 (was 130623540901047), texture 127768033413020 |
| Sunglasses | 3D | mesh 110391672627241 (was 137671725400612), texture 137438891975754 |
| Classic T-Shirt | flat | image 113536955200846 |
| Everyday Runners | 3D | mesh 88334815846057 (was 130502869989647), texture 72612805723497 |
| Hi-Vis Work Vest | 3D | mesh 87328969175463 (was 131023871304345), texture 130295645065718 |
| Canvas Backpack | 3D | mesh 114948750335038 (was 112014196165812), texture 107234843704413 |
| Hartwell Work Shirt | flat | image 138686468849311 |
| Knit Beanie | 3D | mesh 111634347052593 (was 90020250452779), look `ServerStorage.PropLooks.ThreadsBeanie` (below) |
| Casual Hoodie | flat | image 85967996497867 |
| Performance Runners | 3D | mesh 129042371859814 (was 73906157995896), texture 89088265059848 |
| Denim Jacket | flat | image 99946595352237 |
| Classic Denim Jeans | flat | image 127607692767776 |
| Wristwatch | 3D | mesh 96418472017926 (was 109439358110067), texture 94567091403280 |
| Leather Jacket | flat | image 120805145758853 |
| Maplewood Elite Runners | 3D | mesh 140628692982755 (was 74118755322239), texture 134735747091697 |
| Maplewood Professional Cap | 3D | mesh 107215514459349 (was 78476443213793), texture 79994333488512 |

**The beanie's look is saved in the place, not in git.** Every generated beanie came out cream,
grey, brown or beige. Its texture (110914001934765, the rib knit) is kept as the colour map of a
SurfaceAppearance tinted charcoal (Color 160, 166, 178), saved as
`ServerStorage.PropLooks.ThreadsBeanie`. Its Props entry names that look (`withLook`), and the
prop builder copies it onto the part. A SurfaceAppearance's colour map can't be set by a game
script, so the look has to live in the place. If it is ever missing, the beanie shows its
untinted texture and the server warns.

**Backup and recovery (2026-12-12).** The approved look is kept twice and is never regenerated:
1. `ServerStorage.PropLooks.ThreadsBeanie`: the one used.
2. `ServerStorage.PropLooksBackup.ThreadsBeanie`: a copy, saved in the place since version 413
   (Phase 7.4). `PropService` uses it if the first is missing.
3. The place's version history: version 407 (Phase 7.3 completion) has the look; 413 and later
   have both copies.
4. If both are lost, paste this in Studio's command bar (Edit mode; plugin and command-bar
   scripts may set the colour map) and save the place:

```lua
local SS = game:GetService("ServerStorage")
for _, folderName in { "PropLooks", "PropLooksBackup" } do
	local folder = SS:FindFirstChild(folderName) or Instance.new("Folder")
	folder.Name = folderName
	folder.Parent = SS
	if not folder:FindFirstChild("ThreadsBeanie") then
		local look = Instance.new("SurfaceAppearance")
		look.Name = "ThreadsBeanie"
		look.ColorMap = "rbxassetid://110914001934765" -- the rib knit texture
		look.Color = Color3.fromRGB(160, 166, 178) -- charcoal tint
		look.AlphaMode = Enum.AlphaMode.Overlay
		look.Parent = folder
	end
end
```

The values: ColorMap 110914001934765, Color (160, 166, 178), AlphaMode Overlay, no normal,
roughness or metalness map; the beanie mesh is 111634347052593 (the F07.3 mesh; it was
90020250452779).

Regenerated for colour: the Professional Cap and the Elite Runners first came out bright kelly
green; both were made again in deep forest green.

Rejected along the way (samples):
- a royal-blue cap with a red leaf (not navy);
- a runner with three side stripes (too close to a real brand).

Screenshots are in the notes folder: `phase73-samples/` (the three samples on five bodies) and
`phase73-catalog/` (the full catalog worn, tools, bike, swimming, Shopping and the Wardrobe).

## Body types checked

**The three samples** (cap, runners, denim jacket) were checked on five bodies: the test player's
own R15 avatar (thick hair with a built-in beanie, shades and a chain), R15 classic, R15 with Rthro
proportions, R15 slim and R6. Standing, running and on the bike; nothing floated or clipped.

**The other 12 pieces** were checked on the test player's own R15 avatar only (see the Phase 7.3
completion in [MILESTONE_7_PLAN.md](MILESTONE_7_PLAN.md)). They are sized from the body's own
parts, like the samples, but they were not photographed on the other four bodies.

## Limits (accepted for the first release, 2026-12-12)

1. **Outerwear can't layer over a separate top.** A flat jacket and a flat tee both use the one
   shirt slot. That's why the jackets' art includes their own undershirt. True layering needs
   Roblox's layered clothing.
2. **Clothing is flat.** Jackets, hoodies, shirts and jeans are classic templates, so they hug the
   body rather than hang. They look right on blocky and Rthro bodies, and flatter on very detailed
   avatars.
3. **The same shoe is on both feet.** The generator makes one shoe and Roblox can't mirror a mesh,
   so the left foot wears a copy of the right. On a symmetrical runner this is hard to notice.
4. **R6 has no feet.** On R6 the runners sit at the bottom of each leg.
5. **Big hair can swallow a hat** while "Hide my hair under hats" is off (the default). Turning it
   on fixes it for that player.
6. **Your own items are hidden while covered.** The cap or beanie hides your own hat; the
   sunglasses hide your own face accessory (glasses); the jacket and tops hide your own layered
   top; the runners hide your own shoes; with the hair switch on, hats also hide your hair. All
   come back on Take off or "My own avatar". Other accessories (necklaces, chains) are never
   touched.
7. **Roblox's accessory scaling is switched off for these pieces.** They're already sized to the
   body. Without this, Roblox shrank the cap again inside an Rthro head.
8. **The first player on a new server** is dressed about 8 seconds after the server starts: the
   worn 3D pieces are built first after the world, before the home furniture (2026-12-12; was
   about 15 s, when the outfit waited for all 46 pieces). On a running server, a joining or
   respawning player is dressed as soon as their avatar loads.
9. **Blocky torsos get a roomier vest** (Phase 7.6): on R6, and on R15's default blocky torso
   (mesh 7430071038), the hi-vis vest is 1.35 × 1.75 the torso instead of 1.1 × 1.3, because the
   square corners came through at the shoulders and sides. Rounded torsos keep the approved fit.

**Body types (Phase 7.6):** all 15 pieces and the cap were worn in four outfits on R15 classic,
Rthro-proportioned, slim and R6 bodies (Roblox's default blocky bodies at those proportions, not
real Rthro meshes). Only the vest needed a change (above). A full Running Club run wearing 8 pieces
gave the normal rewards; clothing adds no mass and doesn't change walking speed.

## Future lifestyle enhancement: advanced clothing (not in Milestone 7)

Not built, and no outside 3D tools are brought in for it now. Kept here for a later milestone:
- Roblox layered clothing (3D jackets, hoodies and jeans that drape and layer over a separate top),
  which needs caged meshes made in a 3D tool;
- more than one shirt layer (a jacket over a chosen tee);
- mirrored left and right shoes;
- footwear shaped for R6;
- more collections (athletic, seasonal) as new `Feet`, `Head` or `Shirt` pieces, with no new code.
