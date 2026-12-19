# Graphics upgrade backlog

Improvements to come back for once newer areas have better techniques and assets. Keep moving forward; these wait. Add an item whenever we accept "good enough for now".

Each entry: **area**, what's wrong or could be better, and an idea for fixing it.

## Benchmark house (2026-12-08)

- **Pines** are sparser than the reference picture. Find a fuller store pine, or add generated needle clusters the way the blossoms were added.
- **Birch crown** reads as blotchy leaf balls up close. Look for a birch with leaf cards, or retexture the leaf balls.
- **Oak:** the store oak rendered almost black, so a spreading tree stands in. Find a real oak.
- **Salvia** rendered as solid blue posts and was left out of the beds. Regenerate it, or find a store salvia.
- **Blossom petals** (dogwood flowers made 28% smaller and fewer white ones on 2026-12-08, as asked) are plain colors with no center detail. Make a small petal texture with a yellow center.
- **Gardening job vs. decorative flowers:** the job's planting spots overlap the bed's flowers. Keep the job strip of each bed open, or have the job replace decorative plants.
- **Interior:** furnished, but plain walls and floors. Add trim, rugs, lamps and art.

## Mowing (2026-12-09)

- **Mowing stripes:** the old light and dark stripes went with the blocks. Bring them back as a seamless effect (for example a decal laid along each finished row), not per-spot squares.
- **Garden beds and the park** use the same short terrain grass; check the park still looks right.

## Maplewood houses (2026-12-09)

- **Part count:** about 5,300 parts for 8 houses, mostly window muntins, shutter louvers and railings. Merge the small trim into fewer parts, or swap far-away detail for simpler versions, before adding more streets.
- **Interiors:** the ranch and Cape Cod have rooms and lights but no furniture, and the Cape Cod has no upstairs (the dormers look into the attic). The colonials are unfurnished too. Furniture comes with the lifestyle milestone.
- **Colonial module** still has its own builder. Move it onto `Home` so all designs share one code path.
- **Flower beds** are bare soil until a player does the gardening job. Add a few permanent shrubs at each end so they never look empty.
- **Front yards:** the lawn part shows a dark outline edge in Edit mode (Play replaces it with terrain grass).
- A runtime asset (`rbxassetid://203785492`) fails with "Asset type does not match". Traced on 2026-12-10 (4G): it is "Pop Close Sound", a 2015 audio asset, being asked for as some other type. It is not in the game: not in any script, not in any property or attribute of the place, and not in anything the game loads while running (the store car, the avatar). That held across about 95,000 instances on the server and 51,000 on the player's side during a playtest. It appears three times about 10 s after start. That points to something outside the game (a Studio plugin or Roblox's own interface). Harmless. To confirm, open the developer console (F9) in the published game: if it isn't there, it's Studio-only.

## Main Street shops (2026-12-09)

- **Road paint** is clean and bright everywhere. Add a little wear (faded patches) and curb ramps at the crosswalks.
- **Parking bays** are empty. A couple of parked cars would make the street feel used (show the user any new car model first).
- **Interiors:** shelves, racks and bikes, but bare walls and one flat ceiling. Add wall shelving, price signs, baskets, a rug in Threads and a fitting room.
- **Shelf goods** in Maple Market are one generated shelf model repeated. Add varied products (bread, dairy case, bins).
- **Side and back walls** are plain siding. Add a back door, side windows and a dumpster or crates behind.
- **Streetlights** only run along the shop block. Extend them along the rest of Main Street and Maple Ave, and add a night look (the lamps have warm lights that only show in the dark).

## Apartment (2026-12-09)

- **Upstairs** is an empty shell behind half-drawn blinds. Give a few windows a lit room or curtains.
- **Front door** is a plain panel door; the reference has a small window in it. Add a glass-lite door option to `Pieces.door`.
- **Ground floor sides** have no windows (furniture stands against those walls). Add one small window per side if the layout allows.
- **Studio interior** still has the older materials and furniture from the greybox. Bring it up to the kit look.

## Park and skyline (2026-12-09)

- **Shop and apartment beds** (Main Street gap beds, window boxes, the apartment's beds) still use the older, chunkier flower models. Swap in the realistic clumps.
- **ParkHydrangea** came out chunky; regenerate it or keep it rare.
- **Skyline at night:** no lit windows yet (only the signature tower's crown glows). Add a few warm window bands that turn on after dark.
- **Stone towers** repeat one shape; give the old financial district two or three crown styles.
- **Signature tower** has no name or sign yet; name it when its career or ownership milestone is designed.

## Community Center and playground (2026-12-09)

- **Upstairs:** the center block has a second row of windows but no upper floor; the lobby is open to a 23-stud ceiling. Add a mezzanine or offices when a career needs them.
- **Furniture** is simple blocks (desks, chairs, monitors, boards). Swap in generated office furniture and computers.
- **Service spots** (`MunicipalContracts`, `CareerOpportunities`, `CareerTraining`, `Certifications`) are invisible parts with no prompt yet; they wait for the progression plan.
- **Back of the building** has plain brick walls and no back door or parking.
- **Playground** has no kids or sounds, and the swings do not move.

## Maplewood greybox (until it is rebuilt)

- **Roads:** flat parts. Add curbs, crosswalk paint, manholes and street furniture.
- **Trees:** the older code-grown mesh trees. Swap in the store trees with `Scene.place`.
- **Grass:** terrain blades only appear in Play. Check that they match the muted lawn color of the benchmark.

## Customers as residents (2026-12-10)

Noncritical, accepted to keep Living Maplewood moving. Each customer's own notes are in
[characters/CUSTOMERS.md](characters/CUSTOMERS.md).

- **Faces:** close to the portraits in age, hair and clothing, not exact likenesses (accepted).
  Regenerate one with a portrait image as reference if the generator gains image input.
- **Glasses** (Mrs. Henderson, Mr. Brooks and anyone else whose portrait has them) are thin parts
  welded to the head: they read as flat wire at close range. Replace them with a modeled glasses
  mesh shared by all of them.
- **Mrs. Henderson:** the skirt came out charcoal rather than the portrait's color and her skin a
  little warm.
- **Mr. Alvarez:** his polo came out nearly black instead of the portrait's deep burgundy.
- **Colors and details that drifted** (regenerate with plainer color words when there's time):
  Ms. Rivera's hair and skin are darker than her portrait and her hat band is plain; Mr. Nguyen
  looks younger than 50 with no gray at the sides; Mrs. Grant's hair is light brown, not
  honey-blonde; Miss Reed's expression reads worried rather than a big smile; Mr. Cooper's shirt is
  dark navy, not denim; Mr. Russo's apron bib is white with only the lower half green, and his beard
  is dark, not salt-and-pepper; Miss Harper's hair is pulled back, not loose at the shoulders;
  Mr. Collins's nose has a slight purple tint.
- **Shared animations:** everyone uses the idle, gardening, mail and looking-around animations
  made for Mrs. Henderson, so younger customers move a little gently. Generate a set per age group
  (adult, older) with livelier idles.
- **Neighbors on the stoop:** the three apartment neighbors can all be on their shared stoop at
  once, side by side facing the street. Turn them toward each other there, as if chatting.
- **Soft faces at first:** a newly generated body's face can look blurry for a while after
  upload, until Roblox finishes processing its textures (Mr. Nguyen's on 2026-12-10). Check again
  in a later playtest.
- **No sitting:** nobody sits on porch chairs or the park and Community Center benches yet. Add a
  sit animation and seat spots.
- **Mrs. Foster** keeps off the park's loop path (low branches over it) and the fountain circle
  (benches close to the rim). Raise the canopies or widen the circle, then give her those walks.
- **Indoors:** residents stay outside: the apartment neighbors use the front, shop owners the
  sidewalk. Add doorway walk-ins (fade at the door) for believable comings and goings.
- **Walk pace** is measured by a joint calculation (CHARACTER_STANDARD.md), not in play. Watch
  for slight foot sliding and fine-tune `PACE` per customer.

## Neighborhood pedestrians (2026-12-10)

Noncritical, accepted to keep Living Maplewood moving ([characters/PEDESTRIANS.md](characters/PEDESTRIANS.md)).

- **Body detail:** each generated body is about 50,000 triangles, as heavy as a customer; the
  generator has no lower-detail option. Make simpler versions for pedestrians (or for anyone far
  off) if phones struggle in the Milestone 4G tests.
- **Clothing colors:** the generator bakes clothes into one texture per body, so outfits can't be
  recolored per pedestrian. Variety comes from 10 bodies, size, walking speed and the dogs. Generate
  a few more bodies, or use separate layered clothing, for more variety.
- **Birch Ct:** there's no crosswalk across it, so pedestrians only use its north sidewalk and
  never walk the south side. Paint one (with the curb ramps above) and link it.
- **Community Center walks:** pedestrians go no farther than the end of the path from Main Street;
  a big maple's low branches hang over the walks round the building. Raise its canopy, then add
  those walks.
- **Park loop leaves:** a few park trees' leaves hang into the loop path at head height, so a
  walker's head can pass through them (trunks are well clear). Raise those canopies (the same fix
  as Mrs. Foster's walks above).
- **Shared animations:** everyone walks and runs with Roblox's default R15 walk and run and stands
  with the customers' idle and look-around animations. Livelier idles per age group and a phone
  check or wave now and then would make them feel more natural.
- **Dog leash** is a straight beam from hand to collar. A slight sag would look more natural.
- **Colors that drifted:** the teenage girl's lavender sweatshirt came out pink; the senior woman's
  shoulder bag and the tote bag barely show. Regenerate with plainer color words when there's time.
- **Park view in Studio** renders slowly (about 200 ms of render time a frame in a playtest, with
  or without anyone drawn). Look at it with the other world tests in Milestone 4G.

## Vehicle traffic (2026-12-10)

Noncritical, accepted to keep Living Maplewood moving ([TRAFFIC.md](TRAFFIC.md)).

- **Tire sounds:** only a quiet engine sound that rises with speed. Add a soft tire roll and a
  light brake squeal at stops if it feels too quiet.
- **Street ends:** vehicles appear and vanish at the edge of the map (out of sight when they can).
  A fade, or a road that bends out of view, would hide it better.
- **Pedestrians don't watch for cars:** they cross after looking both ways but don't wait for an
  approaching vehicle; the vehicle always waits for them instead. Let them hold back when a vehicle
  is close so it looks mutual.
- **Parked cars:** no vehicles park in the Main St bays or on driveways yet. A few parked (never in
  job driveways) would make the streets feel fuller.
- **Headlights and night driving:** only the brake and signal lights light up. Add lit
  headlights with day and night (Milestone 4F).
- **Body detail:** 35 to 55 parts a vehicle from Roblox's own packs. Fine for 5 vehicles; check on
  phones in Milestone 4G, and use simpler bodies for distant vehicles if needed.
- **Easing past a player** drives through them at walking pace (traffic has no collisions). A short
  horn tap first would make it read better.
- **More variety:** more colors per type (two-tone, roof racks) or a fifth type (a small hatchback).

## Active businesses and public spaces (2026-12-10)

Noncritical, accepted to keep Living Maplewood moving ([BUSINESSES.md](BUSINESSES.md)).

- **Sitting down and standing up** is a quick change of pose, not a lowering motion. A short
  blend in and out of the sitting animation would look smoother. The dog also moves a step when
  its walker sits or stands.
- **Fountain and playground benches** are not used: the fountain benches sit tight to the rim and
  the playground benches are off the walking paths. Add spots for them if the park looks empty
  there.
- **The gazebo** is only stopped at outside, as before; no one goes in or sits inside it.
- **Narrow aisles:** when two people pass in a shop aisle, the step-aside that keeps them apart can
  bring them close to a shelf. Rare with 3 shoppers; worth a look if more go inside.
- **Shop owners never go outside** (to sweep, to the produce stand, for a break). Add an outside
  spot or two once shop jobs and purchases exist, so it never gets in their way.
- **Counter visits** are standing only. A short hand-over gesture at the till would read better.
- **The Community Center** has visitors only in the lobby; the meeting rooms and offices aren't
  used.

## Environmental atmosphere (2026-12-10)

Noncritical, accepted to keep Living Maplewood moving ([ATMOSPHERE.md](ATMOSPHERE.md)).

- **Volumes by ear:** every level was set from the recordings' measured loudness, not by
  listening. Tune them in `Config/Ambience.luau` after a listen on speakers and on a phone.
- **Footsteps for people and dogs:** residents and pedestrians walk silently; only players'
  characters have footsteps. Quiet, nearby-only steps for them would add a lot.
- **Plastic and odd floors:** benches, the gazebo floor and anything else not listed keep Roblox's
  own footsteps. Give the gazebo a wood sound if it reads oddly.
- **Room shapes:** each room is its building's interior box. Porches, the shop doorways and the
  Community Center passages count as outdoors; fine for now.
- **No sound through walls:** the fountain and birds are heard the same through walls (Roblox's
  sound blocking is off). Rarely noticeable since they're outdoors and the room sound covers it.
- **More birds and places:** birds only sing from trees; the garden beds in Maplewood's yards and
  the Community Center grounds have no butterflies. Add a few if the yards feel still.
- **Shop accents:** a cooler hum by the grocery's drinks, a ticking wheel in the bike shop,
  hangers sliding in Threads, each heard only near it.
- **Tree sway** moves whole trees a little; leaves don't flutter on their own. A per-leaf flutter
  would need trees built with bones, which ours aren't.
- **The fountain** streams are flat beams; up close at a low angle they can look thin. A water
  curtain mesh on the middle bowl would hold up better at close range.
- **Day and night (4F):** the birds should quiet down, crickets come in, and the town bed change
  in the evening.

## Day and night (deferred 2026-12-10, was Milestone 4F)

Deferred: Maplewood keeps its fixed afternoon daylight. Lighting, sky, fog and colour settings
stay exactly as they are until this is approved. When it comes back, the plan is:

- **Sky:** the sun crosses the sky over a set day length (for example 20 to 30 real minutes),
  with sunrise and sunset colors, and a short, gentle night that stays bright enough to play.
- **Lights:** shop windows, porch lights, streetlamps and the Community Center come on at dusk
  (their lights are already in the place, mostly off or dim in daylight).
- **People:** fewer pedestrians and vehicles at night (Config/Districts can carry day and
  night numbers); vehicles get headlights; customers' routines get an evening part (indoors, porch
  lights on). Routines are already driven by the server's clock, so they take a time of day.
- **Sound:** birds quiet down at dusk, crickets come in, the town sound drops (Config/Ambience).
- **Jobs:** decide whether jobs run at night, or which ones (no job rules change until then).
- **Cost:** moving shadows cost more on phones than the fixed sun; test on a device first.

## Home furniture (2026-12-12, Milestone 7.2)

- **Stretched pieces:** the generator keeps its own proportions, so a few pieces were stretched
  one way to real size (at most about 1.4 times): most visibly the Urban Living bed (longer) and
  the floor lamps (taller poles). Regenerate them when the generator can be given proportions,
  or with a reference picture.
- **Armchairs are a little low** (about 3.3 to 3.5 studs against the sofas' 4.2): the diagonal
  spot holds 5.2 studs across. A bigger armchair needs a bigger corner.
- **Modern Comfort floor lamp:** its shade reads darker than cream in the studio's light.
- **Urban Living dining chairs** are joined to the table's base in the mesh (one piece); fine from
  the room, odd up close.
- **Natural Retreat armchair** has pale linen cushions, not sage (the sage try came out a bright
  green). Another try could bring the sage in.
- **Area rugs** are stretched from square generations (most visibly the jute weave). A rug made
  from a flat texture on a thin part would be sharper.
- **The TV** is one shared flat-screen. Each collection could have its own (wall-mounted for
  Urban Living, for example).

## Clothing (2026-12-12, Milestone 7.3)

- **Caps on big hair:** done (Phase 7.3 completion): the optional "Hide my hair under hats" switch
  in the Wardrobe, off by default. With it off, big hair still swallows a hat.
- **Advanced clothing (future lifestyle enhancement, accepted as a limit for now):** layered 3D
  clothing, a jacket over a chosen top, mirrored shoes and R6 footwear. Not before a later
  milestone; no outside 3D tools for it now.
- **The 12 newer pieces on other bodies:** done (Phase 7.6): all 15 and the cap on R15 classic,
  Rthro-proportioned, slim and R6 bodies. The hi-vis vest was refitted for blocky torsos; the rest
  sat correctly. Still to see: real Rthro mesh bodies (the check used Roblox's default blocky
  bodies at those proportions), and the wristwatch up close.
- **One shoe on both feet:** the generator makes one shoe and Roblox can't mirror a mesh. A
  separate left shoe (a second generation, or a mirrored mesh made outside Studio) would fix it.
- **Flat jackets, hoodies and jeans:** they hug the body. Real layered clothing (cages) would let
  a jacket hang over a tee and layer properly, but needs a 3D tool to author the cages.
- **R6 shoes** sit at the bottom of the legs (R6 has no feet). Fine from a distance.

## Phase 7.6 (2026-12-12)

- **Streaming before Westbridge:** evaluate StreamingEnabled, district loading, memory and
  multiplayer scale in a copy of the place before Westbridge is built (it stays off until then;
  shadows and the look stay as they are).
- **A test bot that can finish indoor jobs:** the Studio bot gets stuck indoors, so long real
  sessions (pacing, Apartment Cleaning, Hardware Delivery) need a player. Pathfinding for the bot
  would let Claude measure pacing in Studio.
- **Texture warnings:** 11 newer furniture and clothing textures showed "Asset content
  representation is being generated" in Studio. Check they appear on a phone; re-upload any that
  never do.

## Messages (2026-12-12, Milestone 7.4)

- **View in Contacts opens that customer.** Today a thank-you's "View in Contacts" opens Contacts
  at the top of the list; the player then finds the customer. Accepted for 7.4; later it should
  open (or scroll to) that customer's card.
- Not planned (decided 2026-12-12): a saved delivery queue for routine thank-yous. A thank-you
  still waiting its 20–45 s when the player leaves is simply not sent. One-time progression
  messages (Mr. Collins at level 10) are saved at once and are never lost.

## Westbridge, Milestone 12.3 review (2026-12-16)

- **Bike-lane symbols (approved "eventually"):** white bicycle symbols and arrows on the green
  bike lanes of the boulevard, Gateway Drive and Commerce Way, at each block start and after each
  crossing. Flat painted parts like the accessible-stall symbol (TECHNIQUES.md).
- **Traffic lights (room reserved now):** signal poles go on the corner squares of the boulevard's
  intersections, about 2.5 studs back from both curbs (x ±27.5 at z −453.5 and −416.5 for Gateway
  Drive; z −788.5 and −751.5 for Commerce Way), and on the sidewalks at the Service Road (x −415
  and −385) and Westbridge Loop junctions. All of those spots were checked clear on 2026-12-16.
  The intersections are 48 × 32 with square corners, which van and box-truck turns already clear.
- **Turning lanes (no road rebuilding needed):**
  - *The boulevard:* each direction has 16.8 studs between the median and the bike lane, plus the
    6-stud median. A left-turn bay at Gateway Drive or Commerce Way comes from shortening the
    planted median's last 30–40 studs and repainting: a 12-stud through lane and a 10-stud turn
    bay fit inside today's curbs.
  - *Gateway Drive and Commerce Way (32 wide):* two 12-stud lanes and two 4-stud bike lanes today.
    A turn bay at the boulevard means repainting the last 40 studs as 11 + 10 + 11 with the bike
    lane becoming a shared lane there, or later moving the curb 5 studs into the 5-stud sidewalk
    and verge (only the curb and sidewalk pieces, not the road).
- **Maple Creek Trail to the Commons Loop:** the two don't join directly. A rider leaves the trail
  at the boulevard (x ±30, z −331) and rides about 185 studs of boulevard bike lane, over the
  bridge and across Gateway Drive, to the loop's south crossing (z −515). A dedicated link (a
  "Creek Link" path beside the boulevard outside the street trees, with a small timber footbridge
  beside the main bridge and a marked trail crossing of Gateway Drive) needs your approval.
- **Water:** Commons Lake and Maple Creek use a part water surface with two drifting ripple layers
  (the review's option 2, the repeat softened with 19- and 31.5-stud scales). Terrain water would
  look better up close but costs more on phones; revisit with the phone numbers.
- **Greybox district films:** Motor Row, Downtown and the other unfinished districts still have
  their tinted floor films; hide each one (Entrance.markers) as its district is finished, since a
  film tints anything sunken under it (the produce truck well read orange).
- **Westbridge night lighting:** the street lamps' lights are on all day in Studio; tie them to a
  day and night toggle when day and night comes back.
- **AI material generation:** Studio's material generator failed during 12.3; the clean-concrete
  and stone looks come from built-in materials for now.
- **The Copper Spoon's stair (2026-12-17):** the one walkable stair built before the shared stair
  builder (`Stairs.luau`, README): 16 solid oak blocks stacked from the floor, each step 0.6 deep
  (the standard is at least 1.0), one handrail. Rebuild it with `Stairs.flight` when you approve a
  refresh; until then it stays as approved. WB Produce's, Harvest's, Brightwater's and Star
  Laundry's upper floors are seen through windows only, with no stair.

## Technical cleanup (2026-12-17)

Not urgent and not visible to players; for a quiet day, each with your approval.

- **"Removed invalid attribute" warnings** (about 500 lines in every playtest log, Lakeside's
  approval): when the game starts, every text attribute in the world longer than 50 characters
  is dropped. They are builders' notes: the event and trade pieces' `Source`, `Events`,
  `FirstUsed`, `Trades`, `Generated` and `Made`, the dogs' `Source`, a few of the academy's
  (`Corners`, `Courses`, `StopLine`, `Suppliers`). Checked: no game code reads any of them (the
  game's scripts in `src` and the scripts in Studio), so no gameplay information is lost; the
  attributes the game uses (`JobType`, `Station` and the rest) are far shorter. The cleanup: keep
  the long notes on the library originals in ServerStorage only (or shorten them), so the log
  shows real problems. **Rule from now on:** any attribute the game reads stays under 50
  characters.
- **Texture memory** (Studio): 200 MB at version 43, 258 at version 45, mostly Lakeside's finishing
  pass (four generated pieces about 22 MB, five photographs about 10 MB); WESTBRIDGE_PERFORMANCE_GUIDE.md,
  version 46. No optimisation pass for now; if the phone shows memory pressure, halve the
  photographs first.
- **Dark Fabric surfaces:** the event stage's skirting and carpet still use Roblox's Fabric
  material, which reads as a rough dark brown at this scale (the reason the black tablecloth is
  smooth). Left as approved; switch them to the smooth black if you'd like them to match.
- **Phone testing:** every Commerce Park building's check on a physical phone stays outstanding
  (MASTER_TEST_CHECKLIST.md, Q1).

## Motor Row follow-ups (tracked separately from 2026-12-18)

Julie, 2026-12-18: "Motor Row construction is now considered complete. Remaining vehicle
replacements, landscaping optimization and noncritical corrections should be tracked separately."
None of these holds up Westbridge gameplay. The completion report is
[MOTOR_ROW_COMPLETION.md](MOTOR_ROW_COMPLETION.md).

**Vehicle replacements** (Transportation & Logistics builds them; the Motor Row builders change
one word each to use them, then rerun their Vehicles sections):
- **A red, paintable day cab** for Commercial Motors. The academy's day cab is one textured mesh
  with no paint panels, so it shows white; Julie accepted white for now. Its red waits in
  `PaintWanted`.
- **Our own sedan and SUV** (Julie's choice, 2026-12-18, over lighter copies of the traffic cars):
  - original models with lightweight geometry and no unnecessary mesh pieces;
  - wheels, glass, lights and paintable body panels as separate parts;
  - consistent sizes and collision shapes;
  - they must fit the parking spaces, dealership displays, repair bays and car wash (today's
    stand-ins: sedan 15.65 long, SUV 15.87; stalls 9 wide);
  - one shared model for driving, with a lighter static variant for displays and parked cars.

  **The existing sedan and SUV stay** until the replacements are built and approved. Pictures go
  to Julie first.
- **Premier's premium sedan and SUV:** its seven stand-ins change with a one-word edit to the
  builder.

**Landscaping optimization:**
- **The lighter boxwood** stays an outstanding performance task until the asset is imported
  (Julie, 2026-12-18). With it:
  - Travel Center planting 234% → 132% of its budget;
  - Economy Motors 130% → 92%;
  - Premier 49% → 35%.

  LANDSCAPING_STANDARD.md has the figures.
- **The Travel Center's planting** would still be over budget. Spacing it out is a visual change,
  for Julie's approval.

**Noncritical corrections:**
- **Two performance readings to repeat** at the next coordinated audit: the Auto Spa's detailing
  view (it read 0 shadow triangles), and Collision & Recovery's views.
- **Auto Service's frontage plants** lean up to 1.3 over the back of Commerce Way's sidewalk.
  Their leaves have no collision. Set them back if they read as crowding.
- **The other districts' floating planning labels** show over Motor Row's views. They're for World
  Development (session started 2026-12-18), as each district is finished.
- **The two pieces of the east boundary line** at x 600 come off when the Business District and
  the corner north of Gateway Drive are finished.
- **Motor Row's long builder notes** (found in the version 86 smoke test). The `About` notes on
  Commercial Motors' tool chest, air compressor and truck tyres, the Travel Center's flood poles
  and the accessible-parking sign, and the `Crossing` note on the driveways, are over 50
  characters. So they're dropped at start-up, with the other "Removed invalid attribute" lines
  (Technical cleanup, above). No game code reads them. Shorten them with that cleanup.

## Asking former customers for work (Julie, 2026-12-19; future gameplay, not now)

With the six-level job window, a player's earliest customers stop calling. Julie wants a later feature that lets a player **ask a previously unlocked customer for work** themselves, from Contacts. It mustn't delay the current Level 11 and 12 work. Owner: Gameplay, with UI/UX & Phone.
