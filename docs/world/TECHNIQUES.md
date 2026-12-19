# Techniques that worked

Notes on how we got each look, so the next district starts from our best methods. Add to this as we learn.

## Lighting and color (the house benchmark)

The settings live in `default.project.json`. Rojo overwrites Lighting from there, so change them there and not only in Studio.

- **Warm afternoon:** ClockTime 15.6, Brightness 2.3, ExposureCompensation -0.15, ColorShift_Top 255,214,160.
- **Soft shadows:** ShadowSoftness 0.75. OutdoorAmbient 122,126,140 lifts the shade without washing it out.
- **Atmosphere:** Density 0.22, Haze 0.25, Glare 0, Color 176,204,236, Decay 118,150,196. This gives a richer sky.
- **Color correction:** Contrast 0.12, Saturation 0.06, Brightness -0.03, Tint 255,248,236.
- **Bloom:** kept low (Intensity 0.12, Threshold 2.4), so white trim doesn't glow.
- **Muted lawn:** tint the lawn texture 186,158,255. That pulls its green toward real grass, about 35% less saturated.

## Depth without ambient occlusion

`Shade.strip` adds a thin invisible part with a dark-to-clear gradient decal (`tools/textures/make-shade.luau` makes the PNG). Strips go along the foundation, on the ground at the base of walls, under eaves, under the porch ceiling and at the top of each window recess. Strength 0.35–0.45 looks natural; more looks like dirt.

## Store models (trees, props)

1. Insert into `ServerStorage` and never into Workspace. Search every descendant for `LuaSourceContainer` and delete them. Free models hide scripts in odd places, even inside a `SurfaceAppearance` (we found `PoseLink`, `CoreSkyboxSystem` and `BloomDefect` there).
2. Measure with a **world** bounding box over all parts. A model's own `GetBoundingBox` can be rotated and wrong.
3. Normalize: a new Model with its pivot at the base center and no rotation. After that, `Scene.place` can size it by height.
4. Roots: set `sink` in the asset's `ASSETS` entry (a share of its height) to push spidery roots under the lawn. Find the right value with horizontal raycasts at heights 0–4 studs and look for where the trunk narrows.
5. Collision: tree crowns don't collide. A `TrunkCollider` cylinder gives the trunk a solid hit box.
6. Free "realistic" store trees vary a lot. Line candidates up on open lawn and screenshot them side by side before choosing. Some render almost black under our lighting.

## Studio AI mesh generation

- Good for small things: flower clumps, single blossoms, props. Poor for whole trees: the leaves come out smeared.
- `generate_mesh` drops a copy into Workspace near the camera. Remove copies named after the prompt text, or they turn up on roofs.
- Generated textures are often grayish. For petals, clear `TextureID` and use a plain bright color with SmoothPlastic; they then stay white on the shaded side. Neon looks flat and cartoonish.

**Furniture (Milestone 7.2, 36 pieces):**
- **Batches of about five at a time.** A batch of eleven hit "Rate limit exceeded" for most of
  them. Generation also fails during a playtest ("only from the server"): stop the play first.
- **Prompts:** start with the collection's name and look, name the materials and colors, end
  with "Premium realistic furniture, … style". For a set, say exactly how many ("exactly two
  chairs, one on the left and one on the right"), or it adds more.
- **The size is a box, not a shape.** The mesh keeps its own proportions inside it, so a bed can
  come out square. Ask for the shape in words ("a long rectangular bed", "a tall narrow bookcase,
  twice as tall as it is wide") and size the box the same way.
- **Thin flat things break** (rugs, prints at 0.2 deep). Generate a rug standing up "like a
  tapestry" and lay it face up (`CFrame.Angles(math.pi / 2, 0, 0)`, so the front faces up).
  Give prints 0.4–0.5 depth.
- **A TV generated with its console had no screen.** Generate the console ("empty top") and the
  TV separately, and stand one on the other (`tvSet` in `Props.luau`).
- **Review on a stage** (a floor high above the map), in a row, then in the room itself from the
  same two cameras for every collection. Delete the stage after.
- **Fronts face −Z.** A bed's headboard is at +Z (its back), so a bed spot facing +Z puts the
  headboard against the far wall.
- **New textures take a few minutes to process:** the output says "Asset content representation
  is being generated" meanwhile. They show normally after.

**Loading many props on demand:** a big catalog shouldn't go in `ReplicatedStorage` (every player
loads it). Build the models on the server in `ServerStorage` after the world is ready. Copy what
one player needs into a disabled `ScreenGui` in their `PlayerGui`, which only they receive. The
client keeps what's in use plus a few recent ones and gives the rest back (`HomeService`, client
`Pieces`).

## Flowering trees

Take a leaf tree and cast rays at its leaf mesh from all around, mostly from the sides and above. At each hit, place a blossom facing outward, upward and a little toward the sun. About 260 flowers at 7.5% of the tree's height looks full without hiding the leaves.

## Flower beds

One raised bed per side, with a single sandstone border (Cobblestone, 198,164,124) and mulch just below its top. Plant in rows by height: foxglove and cosmos at the back, daisies, geraniums and asters in the middle, petunias and alyssum spilling over the front. Two separate strips read as a "double planter".

## Checking the look

- Compare from the same three-quarter camera each time: `[2948, 6.5, -24]` looking at `[2994, 12.5, 1]` for the benchmark house.
- `screen_capture` sometimes returns the previous image. Move the camera a fraction of a stud to force a fresh capture.
- Pictures the user sends as `.webp` must be converted to JPG (PowerShell PresentationCore) before `store_image` will take them.

## Putting kit houses on the code-built map

- The map generator (`tools/build-map.luau`) keeps every lot's job sites (lawn, beds, driveway, parked car), the front walk and the mailbox. Its greybox houses are switched off (`GREYBOX_HOUSES = false`).
- The kit reads each lot's position from its `Lawn` part, so the two never disagree. It builds the houses in Studio into `Workspace.Maplewood`, which is saved in the place.
- Every front door lines up with the lot's walk (lot x 22.5). Each design's front wall is set so its porch clears the flower beds.
- **Job spots are worked out live:** any solid, visible part on a lawn, bed or driveway blocks spots. After building, check with `GetPartBoundsInBox` over each job part; the garage door trim once poked 0.2 studs over the driveway.
- **Grass blades:** terrain grass with blades grows from the map's mask, which doesn't know about Studio-built things. Mark houses, garages and walks with the attribute `NoGrass = true`, and GrassService gives them bladeless terrain.
- **Lots got deeper** (Birch Ct moved from z 110 to 126, map half-size from 200 to 232) to fit full-size houses with backyards. `lune run tools/build-map` checks walking times still fit (farthest job 23.8 s of 25).

## Mowing

- **Tall grass is a mesh, not terrain.** Terrain blade length is one setting for the whole map (`Terrain.GrassLength`, set in `default.project.json`), so it can't be tall on one lawn. All terrain grass is kept short (0.1, a freshly mowed lawn), and an uncut lawn gets a tuft of tall grass (`GrassTuft`, an AI-generated textured mesh in `Config/Props`) on every 2-stud mowing spot.
- Each tuft is 1.3 to 1.55 spots wide, turned and sized at random, so neighbors overlap into one lawn with no grid showing. One mesh per spot, with no collision, queries or shadows, keeps a 44 by 33 lawn (about 350 tufts) light on phones.
- Cutting shrinks the tuft into the ground from its base (0.18 s), then deletes it. The ground and terrain are never touched, so there are no holes, steps or seams.
- Clippings are stretched, spinning square flecks (`rbxasset://textures/particles/SquareParticle.png`) thrown out behind the deck, 4 per spot cut.
- Comparing grass meshes: the generated "bushy clump of tall green lawn grass blades" tuft beat a generated flat patch (it came out as a slab) and free store tufts (too sparse). Screenshots in `docs/mowing/`.

## Commercial buildings (Main Street)

- **Shops are houses with a shop front.** They use the `Home` builder (lap siding, shingle roofs, corner boards, dormers, gables), so they sit naturally next to the houses. `Storefront` adds the shop-only openings through `Home.Openings`, so any new design can use `display` and `shopdoor` in its plan.
- **What makes a front read as real:** trim that stands proud of the wall (casings, head caps, sills), a paneled bulkhead under the glass, glass split by mullions with a row of transom lights, an entrance set back about 3.4 studs with a tiled floor and a downlight, a framed sign, and an awning or canopy. Screenshots in `docs/mainstreet/`.
- **Awnings:** use the plain finish. The Fabric texture turned cream and white stripes gray.
- **Interior light:** with light walls, ceiling lights at brightness 0.3 and range 16 (shadows off) look warm without washing out. Display windows get a strip light in the head so the window glows from the street.
- **Collision on cut walls:** a wall with three big openings got a simplified collision shape that covered the doorway. `Storefront.solidFront` makes the cut front wall visual only and adds plain invisible blocks between and above the openings. Test by walking a character in with `Humanoid:MoveTo`: closed door blocks, open door passes, walls and windows block.
- **Plain parts where players start:** a CSG union (cut walls, merged trim, door slabs) loads its shape on each device in the background after joining, sometimes minutes later, and a script can't wait for it. The apartment, where players spawn, showed missing walls. Its walls are tiled from plain parts around the openings (`Storefront.plainWall`), and its windows and doors are built with `Build.plain` on (`Apartment.plainOpenings`): the same pieces, kept as welded parts instead of one solid. Make those parts collide: the default camera passes through parts that don't collide and through invisible ones, so a visual-only wall let the camera start outside the room.
- **Buying hooks in at the counter:** each counter has an invisible `PurchasePoint` (`ShopId`, `Purpose`). The map keeps an invisible `Site` part with `ShopId` on each shop site (`GREYBOX_SHOPS = false`).
- **Window glow:** in daylight, interior lights barely show. Shop window glass is clearer and slightly warm (transparency 0.7), and `Storefront.warmWindows` (Maple Market and Threads) brightens the window strip lights and adds a warm fill light behind the glass.
- **Sign lettering size:** scaled text never grows past 100 pixels tall. At 50 pixels per stud that capped letters at 2 studs whatever the board size; signs now use 32 pixels per stud.
- **Sign text in screenshots** can be blank for a moment right after a rebuild while fonts load. Take the shot again before judging it.
- **Streetlights** stand in line with the gaps between shops and the block ends, never in front of a sign. Low planters go in front of the shops.
- **Gaps between buildings** get a planted strip (stone border, mulch, shrubs, flowers, a small dogwood where it fits, a fence across the back) so they look planned. A gap that carries a path gets a hedge along the path instead.

## Roads

- **Asphalt texture:** `GL_Asphalt` (made with Studio's material generator, maps stored in `default.project.json`). The texture is dark on its own, so road parts are a mid gray (128, 128, 130) that it tints; the original dark road color turned it nearly black.
- **Paint** is a thin part (0.03 tall) with a Concrete finish so it reads as paint, not plastic. No collision, queries or shadows.
- **Layout** (all in `tools/build-map.luau`, Roads section): crosswalks sit on the streets leaving an intersection, not inside it; a stop line 1.5 studs before each crosswalk across the incoming lane (traffic keeps right); a double yellow line from the stop lines out 48 studs, then dashes. Mid-block crosswalks get the same treatment. The shop crosswalk lines up with the path to the Community Center.
- **Parallel parking** in front of the shops: a lane line 8 studs out from the curb and bay lines every 20 studs.

## Putting a kit shell around a map interior (the apartment)

- The studio unit stays in the map generator (its furniture, purchase slots and spawn are code the game relies on). `GREYBOX_APARTMENT = false` sends the old walls, roof, windows and signs to a nil parent, so they are never written, and the kit builds the shell in Studio on the same footprint.
- Make the kit's walls meet the map's room exactly: same outer footprint and 1-stud walls, so the map's baseboards and crown molding still sit on the inner faces. The kit adds the ceiling, since the old upper-floor box used to be it.
- Everything inside was placed relative to the floor and ceiling heights, so raising the studio floor 1.6 studs (for three front steps) was a one-line change in the map (`APT.floor`, `APT.height`).
- Upstairs windows get blinds half drawn, so the empty upper floor doesn't show.
- Walls with many openings get `Storefront.solidWall`: it splits the wall into columns at every opening edge and fills each column around its openings, so stacked windows on two floors work.

## Porch steps meet the front walk

- Steps are counted from the porch floor down to the top of the front walk (`WALK_TOP`, 0.4), not down to the ground. The last rise ends on the walk itself, so the bottom step never sinks into the lawn and the walk runs right under it (0.3 studs of overlap).
- The house kit returns how far the steps reach (`stepsFront`), and Maplewood extends the front walk to exactly that point. `Colonial.build(..., walkTop)` and `Colonial.stepsFront(walkTop)` do the same for the colonial; without `walkTop` (the benchmark scene) it keeps three steps to the ground.

## Tall grass stays on the lawn

- Mowing spots sit on a 2-stud grid, and the server leaves out cells covered by walks, steps or the mailbox. A spot with fewer than four neighbors a cell away is on the edge of the lawn.
- Edge tufts are drawn 0.85–0.95 of a cell wide instead of 1.3–1.55, so they stay inside the lawn and off the walk, driveway and curb; inside tufts still overlap for a full look. On the eight Maplewood lawns this took the tufts reaching over paving or past the lawn's edge from 655 to none.

## Park (Maplewood Park)

- The map keeps only the park lawn (`GREYBOX_PARK = false`); `src/kit/Park.luau` builds everything on it in Studio.
- Curved paths are short straight paver strips along an oval, each overlapping the next by 0.3 studs. Round paving is flat cylinders; a slightly larger brick disc under the pavers shows as a brick band around the edge.
- GrassService keeps blades off the *world-aligned* box of anything marked NoGrass, ignoring rotation. Turned or round pieces get an invisible world-aligned `NoGrass` marker over them instead.
- Natural beds are overlapping mulch discs. Plants go on a jittered grid every 1.25 studs, chosen by how deep inside the bed each point is: low spilling flowers at the edge, mid-height behind, grasses and shrubs in the middle. Packed this tight, little mulch shows.
- Restrained palette: white, lavender, soft pink and green. No yellow or red.
- Flowers that read as real come from generated clumps with natural wording ("many slender spikes covered in tiny blossoms", "a carpet of hundreds of tiny flowers"), not from big single blooms.
- Generated buildings that players walk into (the gazebo) get simple invisible collision: floor, posts and railings, with the entrances open. Their own collision can fill doorways.

## Skyline

- `src/kit/Skyline.luau` builds the distant city in Studio; the map's Skyline folder is empty (`GREYBOX_SKYLINE = false`).
- Distance sells scale: the city sits 700 to 1150 studs out, behind the tree line, so the tree line hides the bases and only the upper floors and crowns show.
- Atmospheric perspective: every color is blended toward the horizon haze, more for farther rows (0.22 at 700 studs, about 0.5 at 1150). The signature tower is hazed a little less so it stands out.
- Silhouettes come from setbacks, chamfered corners, crowns (slanted, stepped, screened, copper pyramids, spires), round and slab towers, and water tanks on the mid-rises, not from more detail.
- Mobile: every piece is non-colliding, shadowless and not raycastable, and each building's pieces are merged by color and material into one solid (`UnionAsync`, automatic render detail). 89 buildings come to 354 parts, where the old greybox was 1,475.
- The signature tower ends the view straight up Maple Ave from the Main Street intersection.

## Gardening job flowers (house beds)

- The house beds are the gardening job's site, so they stay bare soil; the flowers are the ones the player plants (`WorkController`, meshes from `Props`).
- Planted like a cottage border: tall salvia and phlox along the back row, by the house; low petunias, pansies, alyssum, catmint and marigolds in front. A spot is in the back row if the nearest wall along Z (house or porch, rays at two heights, up to 7 studs) has no other spot of the bed between it and the spot. That handles the colonial's bed, which sits 3.6 studs out from its porch.
- Each flower grows to about 2 studs across (`FLOWER_SIZE` 1.9, back row 20% larger), so a finished bed is full on the 2-stud planting grid.
- A finished garden stays planted until the next gardening job at that house starts (when the player arrives). The server keeps the finished work by site (`JobService` `gardens`, all spots cleared) and hands it to players who join later (`GetWork`'s second result). Clients keep it by site (`WorkController` `gardens`) and take it away when new work starts there. Gardens are not saved, so a new server starts with bare beds.

## Community Center (civic building)

- Built with the `Home` builder like the houses, then turned to brick: the siding and gables are switched to `GL_FoundationBrick` with a near-white part color (realistic red brick at about 6.5 studs per tile; `GL_StyleBrick` tiles too large for a big wall). Corner boards are removed. The pediment and trim stay white.
- Traditional American civic style: a tall two-story center block with a front gable, a projecting portico on four round columns (plinth, shaft, capital) under a full entablature and pediment with an oculus, lower side wings, a cupola with clock and weathervane on the ridge, a flagpole and a brick-pier monument sign.
- A building that faces the street on the X axis uses `TURN = CFrame.Angles(0, math.pi/2, 0)` on the `Home` origin, so the plan's front (-Z) faces world -X.
- Openings between blocks are cased passages: lining boards inside the jambs and head, casings on both room faces and a wooden threshold that covers the foundation's top edge.
- Keep the aisles clear: walk every passage in a playtest. Furniture near a passage moves aside rather than the passage.
- Screens face whoever uses them: clerks' and instructors' monitors face behind the desk (the public sees the backs); carrel monitors face their chairs. Desks show their front panel to the room.
- Future services are marked now with invisible parts (`PlaceId`, `Service` attributes) at each desk or board, so the features can hook in later without moving furniture.
- Doors are the usual `DoorService` doors (tag `Door`, Open prompt). A walk test has to open them first.

## Playground (Maplewood Park)

- On the open lawn east of the loop, beside the side path, so it does not crowd the fountain, loop or gazebo, and the existing tree shades it.
- A safety surface of natural, undyed playground wood fiber (`GL_WoodChips`, a generated material at 4 studs per tile on a near-white part, so the chips read small and light tan; the red garden mulch looked dyed and its chips were huge) inside a timber border, a black picket fence (merged into one solid per run) with a gap for the gate, benches for parents inside the fence, a lamp at the gate and a short paver path from the side path.
- The equipment is generated meshes placed with `Scene.place` and solid collision.

## Clothing (Threads, Milestone 7.3)

- **3D pieces are generated like furniture** (`generate_mesh` in Edit mode, batches of 4–5). The
  generator faces the front toward −Z (cap brim, shoe toe). Ask for one plain piece with no logos
  or stripes; stripes read as a real brand.
- **Hold each piece by the body's own attachment.** Make an `Accessory`, put an `Attachment` with
  the body's name (`HatAttachment`, `LeftFootAttachment`, …) inside the handle, and call
  `Humanoid:AddAccessory`. A hand-made weld set up when the piece was added let the shoes drift
  away when the character moved.
- **Size it yourself, then stop Roblox resizing it:** give the handle an `OriginalSize`
  (`Vector3Value`) equal to its size and copy the body part's `AvatarPartScaleType`. Otherwise
  Roblox's accessory scaling resizes it again (a cap shrank inside an Rthro head). Set the size and
  the weld's offsets again after `AddAccessory`.
- **Dress on `CharacterAppearanceLoaded` using the character it passes.** In Studio it can fire
  before `player.Character` is the new body.
- **Hide, don't remove, what a piece covers.** Store the original `Transparency` (or the shirt or
  pants template) in an attribute and put it back on Take off. Never destroy the player's own
  items.
- **Flat shirts are drawn in code.** Draw the 585×559 classic shirt template with C#
  (`System.Drawing` through PowerShell's `Add-Type`), using the template's torso and arm rectangles.
- **Uploading a local PNG:** `upload_image` only takes http(s) URLs, so serve the folder briefly
  on `http://localhost:8765/` with PowerShell's `HttpListener`, upload, then stop it.
- **Test fit in Play, not Edit.** In Edit mode R15 dummies don't solve their joints, so the feet
  are in the wrong place. For several body types, spawn rigs on the server with
  `Players:CreateHumanoidModelFromDescription` (different Height, Width, Head, Proportion and
  BodyType scales) and dress each one.
- **When the generator won't give the colour, tint a saved look.** A part's `TextureID` can't be
  tinted, and a `SurfaceAppearance`'s `ColorMap` can't be set by a script. Make the
  `SurfaceAppearance` in Edit (colour map = the generated texture, `Color` = the tint), save it in
  `ServerStorage.PropLooks`, and have the prop copy it onto its part. Dark tints read as black on
  the avatar; the beanie's charcoal needed a light grey tint (160, 166, 178). Saved looks live in
  the place, so save the place after making one.
- **Re-generate for a colour word the generator ignores:** "forest green" came out kelly green
  until the prompt said "deep dark forest green (#1f4a2c, muted)".
- **Fit each kind from the body part it rests on:** glasses from the head's width at the face
  attachment, the vest from the torso's width down over the hips, the backpack at the body's back
  attachment turned to face backward, the watch round the left lower arm. Tall generated hats (the
  beanie) need their height squashed and their centre raised so the cuff sits on the forehead and
  the crown stays above the head.
- **`AddAccessory` doesn't leave a weld named `AccessoryWeld` here.** Nothing to re-offset; the
  handle's own attachment holds it.
- **Hiding hair is a player choice.** Hide hair accessories only while a hat is worn and the
  player has asked for it (saved per player); keep the original transparency in an attribute and
  put it back whenever the hat comes off.
- **Testing swimming where the map has no water:** fill a small block of terrain water far from
  the map during the playtest (`Terrain:FillBlock(..., Enum.Material.Water)`), swim, then fill it
  with air. Play changes don't stay in the place.

## Westbridge (Milestone 12.3)

- **Part water:** a Glass slab (58, 98, 104), 0.32 transparent, a touch reflective, with two
  drifting ripple textures (`WB.ripples`: Creator Store decal 2295931752, 19- and 31.5-stud tiles
  that never line up, the larger fainter) moved by one client script. Terrain water can't be used:
  GrassService clears terrain at server start. Shore shelves are flat discs and rounded strips at
  slightly different heights, with mud at the waterline.
- **Tinted floor films tint what's below them:** a transparent coloured film over a sunken area
  (the greybox district colours) colours everything under it. Hide a district's film as soon as
  its area is finished (`Entrance.markers`), or every colour test there lies.
- **Grey concrete in this light:** the warm sun and colour correction turn `GL_CleanConcrete`
  beige. Plain Concrete with a cool-neutral grey (about 144–150, 148–154, 154–160) reads grey.
- **Cutting the ground for a recessed area:** `Build.cut` the ground and apron round a truck well,
  then extend any face that lines up with the cut (the dock face) a few hundredths past it, or the
  ground's cut face shows through as grass.
- **Painted symbols:** the accessible-stall wheelchair symbol is flat discs and strips stacked
  0.02 apart (white on blue), non-colliding and shadowless. Bike-lane symbols will follow the same
  pattern.
- **Raised letters and signs:** `WB.signText` on a slim board, TextScaled with a fixed pixels per
  stud, and the text checked from each side it's read from (a mirrored SurfaceGui reads backwards).
- **The recreational trail-sign standard (`WB.trailSign`):** two square dark-walnut posts (0.7
  thick) with gabled caps, a walnut top and bottom rail, and the dark green board (30, 56, 44)
  with cream serif lettering (244, 236, 214) mounted between the posts, clear of the lettering.
  Use it for Maple Creek Trail and every trail after it, Cedarbrook's included.
- **Street lamps:** dark cast iron everywhere (the StreetLamp's own texture tinted 40, 40, 42);
  the bronze finish is for the bridge's lanterns alone (`WB.lamp(..., true)`).
- **Asphalt:** Westbridge roads use `GL_RoadAsphalt1` at (146, 146, 148): fine aggregate, almost
  no cracks. Maplewood's cracked `GL_Asphalt` is unchanged and shared, so never edit the variant.
- **Clearance scans:** before planting near a road, raycast upward along each lane at a van's and
  a box truck's height; before calling a dock usable, place truck-sized boxes against each dock
  and list what they overlap (only the bumpers and seals should).
- **Bank planting without disturbing an approved shape:** give the new planting its own random
  sequence (`Random.new(77)`) so the approved waterline (`Random.new(12)`) comes out the same.
