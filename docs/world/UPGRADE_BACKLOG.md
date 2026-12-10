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
- A runtime asset (`rbxassetid://203785492`) fails with "Asset type does not match". It is not in the saved place, so something loads it at runtime. Trace it.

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

## Job tools (2026-12-09)

- **Pressure washer hose:** nothing joins the washer machine to the spray gun, so the gun looks unconnected. Draw a hose from the machine's outlet to the gun's handle that follows the player: a visible RopeConstraint (dark rubber color, about 0.25 thick) between attachments on the two, or a Beam with a hose texture that sags. Keep the slack so it lies on the ground near the machine.

## Maplewood greybox (until it is rebuilt)

- **Roads:** flat parts. Add curbs, crosswalk paint, manholes and street furniture.
- **Trees:** the older code-grown mesh trees. Swap in the store trees with `Scene.place`.
- **Grass:** terrain blades only appear in Play. Check that they match the muted lawn color of the benchmark.
